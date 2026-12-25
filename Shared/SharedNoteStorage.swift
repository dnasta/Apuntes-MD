import Foundation

enum SharedConstants {
    static let widgetKind = "ApuntesMDWidget"
    static let widgetBundleID = "com.dnasta.apuntesmd.widget"
    static let urlScheme = "apuntesmd"
    static let untitled = "Sin título"
    static let unassignedNoteID = "__sin_asignar__"
}

struct NotePayload: Codable {
    var notes: [Note]
    var selectedID: UUID?
}

/// Almacenamiento compartido entre la app editora (sin sandbox) y la extensión de widget (con sandbox).
///
/// La extensión solo puede leer/escribir dentro de su propio contenedor de sandbox, así que el archivo
/// compartido vive en el Application Support de ese contenedor:
/// `~/Library/Containers/com.dnasta.apuntesmd.widget/Data/Library/Application Support/ApuntesMD/notes.json`
///
/// La app, al no estar en sandbox, puede leer y escribir esa misma ruta directamente.
enum SharedNoteStorage {
    static var widgetSupportBaseURL: URL {
        let homePath = NSHomeDirectory()
        let widgetDataSuffix = "/Library/Containers/\(SharedConstants.widgetBundleID)/Data"

        if homePath.hasSuffix(widgetDataSuffix) {
            // Dentro de la extensión (sandbox): NSHomeDirectory() ya es el Data del contenedor.
            return FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? URL(fileURLWithPath: homePath, isDirectory: true).appendingPathComponent("Library/Application Support", isDirectory: true)
        }

        // App anfitriona (sin sandbox): apunta al contenedor de la extensión.
        return URL(fileURLWithPath: homePath, isDirectory: true)
            .appendingPathComponent("Library/Containers/\(SharedConstants.widgetBundleID)/Data/Library/Application Support", isDirectory: true)
    }

    static var directoryURL: URL {
        widgetSupportBaseURL.appendingPathComponent("ApuntesMD", isDirectory: true)
    }

    static var fileURL: URL {
        directoryURL.appendingPathComponent("notes.json")
    }

    static var assetsDirectoryURL: URL {
        directoryURL.appendingPathComponent("assets", isDirectory: true)
    }

    /// Copia un archivo elegido por el usuario a la carpeta compartida de assets
    /// y devuelve el nombre de archivo asignado (sin ruta).
    static func importAsset(from sourceURL: URL) -> String? {
        let fm = FileManager.default
        let directory = assetsDirectoryURL
        do {
            try fm.createDirectory(at: directory, withIntermediateDirectories: true)
            let ext = sourceURL.pathExtension
            let rawBase = sourceURL.deletingPathExtension().lastPathComponent
            let invalid = CharacterSet(charactersIn: "/\\:*?\"<>|\n\r")
            let cleanedBase = rawBase
                .components(separatedBy: invalid)
                .joined(separator: "-")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let base = cleanedBase.isEmpty ? "archivo" : cleanedBase
            var candidate = ext.isEmpty ? base : "\(base).\(ext)"
            var counter = 2
            while fm.fileExists(atPath: directory.appendingPathComponent(candidate).path) {
                candidate = ext.isEmpty ? "\(base)-\(counter)" : "\(base)-\(counter).\(ext)"
                counter += 1
            }
            try fm.copyItem(at: sourceURL, to: directory.appendingPathComponent(candidate))
            return candidate
        } catch {
            return nil
        }
    }

    /// Migra las notas guardadas por versiones anteriores (Notas de escritorio).
    static func migrateLegacyIfNeeded() {
        let fm = FileManager.default
        guard !fm.fileExists(atPath: fileURL.path) else { return }

        let home = URL(fileURLWithPath: NSHomeDirectory(), isDirectory: true)
        let candidates = [
            home.appendingPathComponent("Library/Containers/com.dnasta.notasdeescritorio.widget/Data/Library/Application Support/NotasDeEscritorio/notes.json"),
            home.appendingPathComponent("Library/Application Support/NotasDeEscritorio/notes.json")
        ]
        for previousURL in candidates {
            guard fm.fileExists(atPath: previousURL.path),
                  let data = try? Data(contentsOf: previousURL) else { continue }
            do {
                try fm.createDirectory(at: directoryURL, withIntermediateDirectories: true)
                try data.write(to: fileURL, options: .atomic)
                return
            } catch {
                // Si falla la migración se intenta con la siguiente ubicación.
            }
        }
    }


    // MARK: - Asignación automática para widgets nuevos

    private static var usedFileURL: URL {
        directoryURL.appendingPathComponent("widget-used.txt")
    }

    private static func usedNoteIDs() -> [String] {
        guard let text = try? String(contentsOf: usedFileURL, encoding: .utf8) else { return [] }
        return text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private static func writeUsedNoteIDs(_ ids: [String]) {
        let fm = FileManager.default
        try? fm.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        try? ids.joined(separator: "\n").write(to: usedFileURL, atomically: true, encoding: .utf8)
    }

    /// Registra que una nota ya está siendo mostrada por un widget.
    static func markNoteUsed(_ noteID: String) {
        var ids = usedNoteIDs()
        guard ids.last != noteID else { return }
        ids.removeAll { $0 == noteID }
        ids.append(noteID)
        writeUsedNoteIDs(ids)
    }

    /// Devuelve el ID de una nota para un widget recién agregado: la nota más reciente
    /// que ningún otro widget esté mostrando; si todas están usadas, la menos usada.
    static func nextNoteIDForNewWidget() -> String {
        let notes = load().notes.sorted { $0.updatedAt > $1.updatedAt }
        guard !notes.isEmpty else { return SharedConstants.unassignedNoteID }

        let used = usedNoteIDs()
        let validIDs = Set(notes.map { $0.id.uuidString })

        if let unused = notes.first(where: { !used.contains($0.id.uuidString) }) {
            return unused.id.uuidString
        }
        if let leastRecentlyUsed = used.first(where: { validIDs.contains($0) }) {
            return leastRecentlyUsed
        }
        return notes[0].id.uuidString
    }

    static func load() -> NotePayload {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let data = try? Data(contentsOf: fileURL),
              let payload = try? decoder.decode(NotePayload.self, from: data) else {
            return NotePayload(notes: [], selectedID: nil)
        }
        return payload
    }

    static func loadNotes() -> [Note] {
        load().notes
    }

    @discardableResult
    static func save(_ payload: NotePayload) -> Bool {
        let fm = FileManager.default
        do {
            try fm.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(payload)
            try data.write(to: fileURL, options: .atomic)
            return true
        } catch {
            return false
        }
    }

    // MARK: - Enlaces profundos

    static func deepLink(for noteID: UUID) -> URL {
        URL(string: "\(SharedConstants.urlScheme)://edit/\(noteID.uuidString)")!
    }

    static func newNoteLink() -> URL {
        URL(string: "\(SharedConstants.urlScheme)://new")!
    }

    /// Devuelve el ID de nota de un enlace `apuntesmd://edit/<uuid>`.
    static func noteID(from url: URL) -> UUID? {
        guard url.scheme?.lowercased() == SharedConstants.urlScheme else { return nil }
        guard url.host?.lowercased() == "edit" else { return nil }
        let component = url.pathComponents.last ?? ""
        return UUID(uuidString: component)
    }

    static func isNewNoteLink(_ url: URL) -> Bool {
        url.scheme?.lowercased() == SharedConstants.urlScheme && url.host?.lowercased() == "new"
    }
}
