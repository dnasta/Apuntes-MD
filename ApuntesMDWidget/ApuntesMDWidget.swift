import WidgetKit
import SwiftUI

struct NoteEntry: TimelineEntry {
    let date: Date
    let noteID: String?
    let title: String
    let content: String
    let hasNote: Bool
    let isUnassigned: Bool
    let displaySize: CGSize
}

struct NoteProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> NoteEntry {
        NoteEntry(
            date: Date(),
            noteID: UUID().uuidString,
            title: "Bienvenida",
            content: """
            # ApuntesMD

            - Escribí en Markdown.
            - Pegá desde Word o el navegador.
            - Hacé clic para editar.
            """,
            hasNote: true,
            isUnassigned: false,
            displaySize: context.displaySize
        )
    }

    func snapshot(for configuration: NoteWidgetConfigurationIntent, in context: Context) async -> NoteEntry {
        if context.isPreview {
            return placeholder(in: context)
        }
        return makeEntry(for: configuration, size: context.displaySize)
    }

    func timeline(for configuration: NoteWidgetConfigurationIntent, in context: Context) async -> Timeline<NoteEntry> {
        let entry = makeEntry(for: configuration, size: context.displaySize)
        return Timeline(entries: [entry], policy: .never)
    }

    private func makeEntry(for configuration: NoteWidgetConfigurationIntent, size: CGSize) -> NoteEntry {
        let notes = SharedNoteStorage.loadNotes()
        let configuredID = configuration.noteID

        guard configuredID != SharedConstants.unassignedNoteID,
              let note = notes.first(where: { $0.id.uuidString == configuredID }) else {
            return NoteEntry(
                date: Date(),
                noteID: nil,
                title: "",
                content: "",
                hasNote: false,
                isUnassigned: notes.isEmpty ? false : true,
                displaySize: size
            )
        }

        SharedNoteStorage.markNoteUsed(note.id.uuidString)

        return NoteEntry(
            date: Date(),
            noteID: note.id.uuidString,
            title: note.displayTitle,
            content: note.content,
            hasNote: true,
            isUnassigned: false,
            displaySize: size
        )
    }
}

struct ApuntesMDWidget: Widget {
    private var supportedFamilies: [WidgetFamily] {
        if #available(macOS 27.0, *) {
            return [
                .systemSmall,
                .systemMedium,
                .systemLarge,
                .systemExtraLarge,
                .systemExtraLargePortrait
            ]
        }
        return [.systemSmall, .systemMedium, .systemLarge, .systemExtraLarge]
    }

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: SharedConstants.widgetKind,
            intent: NoteWidgetConfigurationIntent.self,
            provider: NoteProvider()
        ) { entry in
            ApuntesMDWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("ApuntesMD")
        .description("Mostrá una nota en el escritorio. Hacé clic para editarla.")
        .supportedFamilies(supportedFamilies)
        .contentMarginsDisabled()
    }
}
