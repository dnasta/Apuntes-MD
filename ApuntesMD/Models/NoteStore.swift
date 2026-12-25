import Foundation
import SwiftUI
import AppKit
import UniformTypeIdentifiers
import WidgetKit

@MainActor
final class NoteStore: ObservableObject {
    @Published private(set) var notes: [Note] = []
    @Published private(set) var selectedID: UUID?

    private var reloadTask: Task<Void, Never>?

    static let welcomeText = """
    # ApuntesMD

    - Escribí directamente en Markdown.
    - Pegá texto con formato desde Word, Pages o el navegador (⌘V): se convierte a Markdown automáticamente.
    - Cada cambio se guarda al instante y se refleja en el widget.
    - Para tener varias notas, agregá más instancias del widget y elegí la nota en *Editar widget*.
    """

    init() {
        SharedNoteStorage.migrateLegacyIfNeeded()
        let payload = SharedNoteStorage.load()
        if payload.notes.isEmpty {
            let welcome = Note(title: "Bienvenida", content: Self.welcomeText)
            notes = [welcome]
            selectedID = welcome.id
            persist()
        } else {
            notes = payload.notes
            if let id = payload.selectedID, notes.contains(where: { $0.id == id }) {
                selectedID = id
            } else {
                selectedID = notes.first?.id
            }
        }
    }

    // MARK: - Consultas

    var selectedNote: Note? {
        if let id = selectedID, let note = notes.first(where: { $0.id == id }) {
            return note
        }
        return notes.first
    }

    var selectedTitle: String {
        selectedNote?.title ?? ""
    }

    func content(for id: UUID) -> String {
        notes.first(where: { $0.id == id })?.content ?? ""
    }

    // MARK: - Mutaciones

    func selectNote(_ id: UUID) {
        guard notes.contains(where: { $0.id == id }), selectedID != id else { return }
        selectedID = id
        persist()
        scheduleWidgetReload()
    }

    @discardableResult
    func addNote() -> UUID {
        let title = uniqueTitle()
        let note = Note(title: title, content: "")
        notes.append(note)
        selectedID = note.id
        persist()
        scheduleWidgetReload(immediate: true)
        return note.id
    }

    func renameSelected(title: String) {
        guard let index = selectedIndex else { return }
        guard notes[index].title != title else { return }
        notes[index].title = title
        notes[index].updatedAt = Date()
        persist()
        scheduleWidgetReload()
    }

    func updateContent(_ content: String, for id: UUID) {
        guard let index = notes.firstIndex(where: { $0.id == id }) else { return }
        guard notes[index].content != content else { return }
        notes[index].content = content
        notes[index].updatedAt = Date()
        persist()
        scheduleWidgetReload()
    }

    func deleteSelectedNote() {
        guard notes.count > 1, let index = selectedIndex else { return }
        notes.remove(at: index)
        let nextIndex = min(index, notes.count - 1)
        selectedID = notes[nextIndex].id
        persist()
        scheduleWidgetReload(immediate: true)
    }

    // MARK: - Enlaces profundos

    /// Atiende `apuntesmd://edit/<uuid>` (clic en un widget) y `apuntesmd://new`.
    func open(url: URL) {
        if let id = SharedNoteStorage.noteID(from: url) {
            if let note = notes.first(where: { $0.id == id }) {
                selectedID = note.id
                persist()
            }
        } else if SharedNoteStorage.isNewNoteLink(url) {
            addNote()
        }
        scheduleWidgetReload(immediate: true)
    }

    // MARK: - Exportar a .md

    @MainActor
    func exportSelectedNote() {
        guard let note = selectedNote else { return }

        let choice = NSAlert()
        choice.messageText = "Exportar nota como Markdown"
        choice.informativeText = "Markdown clásico quita las marcas extendidas de color, iconos y gráficos. Markdown extendido conserva el formato completo de ApuntesMD."
        choice.addButton(withTitle: "Markdown clásico")
        choice.addButton(withTitle: "Markdown extendido")
        choice.addButton(withTitle: "Cancelar")

        let selection = choice.runModal()
        let exportContent: String
        switch selection {
        case .alertFirstButtonReturn:
            exportContent = GraphicMarkdown.removingDirectives(from: ColorMarkdown.removingDirectives(from: note.content))
        case .alertSecondButtonReturn:
            exportContent = note.content
        default:
            return
        }

        let panel = NSSavePanel()
        panel.title = "Exportar nota como Markdown"
        panel.prompt = "Exportar"
        panel.canCreateDirectories = true
        panel.isExtensionHidden = false
        panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        panel.nameFieldStringValue = "\(sanitizedFilename(note.displayTitle)).md"

        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            try exportContent.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            let alert = NSAlert()
            alert.messageText = "No se pudo exportar la nota"
            alert.informativeText = error.localizedDescription
            alert.alertStyle = .warning
            alert.runModal()
        }
    }

    private func sanitizedFilename(_ title: String) -> String {
        let invalid = CharacterSet(charactersIn: "/\\:*?\"<>|\n\r")
        let cleaned = title
            .components(separatedBy: invalid)
            .joined(separator: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? "Nota" : cleaned
    }

    // MARK: - Persistencia y widgets

    private var selectedIndex: Int? {
        guard let id = selectedID ?? notes.first?.id else { return nil }
        return notes.firstIndex(where: { $0.id == id })
    }

    private func uniqueTitle() -> String {
        let existing = Set(notes.map(\.title))
        var number = 1
        while existing.contains("Nota \(number)") {
            number += 1
        }
        return "Nota \(number)"
    }

    private func persist() {
        SharedNoteStorage.save(NotePayload(notes: notes, selectedID: selectedID))
    }

    private func scheduleWidgetReload(immediate: Bool = false) {
        reloadTask?.cancel()
        if immediate {
            WidgetCenter.shared.reloadTimelines(ofKind: SharedConstants.widgetKind)
            return
        }
        reloadTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled else { return }
            _ = self
            WidgetCenter.shared.reloadTimelines(ofKind: SharedConstants.widgetKind)
        }
    }

    /// Fuerza la actualización de los widgets antes de cerrar el editor.
    func flushWidgetReload() {
        reloadTask?.cancel()
        WidgetCenter.shared.reloadTimelines(ofKind: SharedConstants.widgetKind)
    }
}
