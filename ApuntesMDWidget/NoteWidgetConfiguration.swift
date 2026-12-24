import AppIntents
import Foundation

/// Opciones dinámicas para el parámetro "Nota" del widget: una entrada por cada nota guardada.
struct NoteOptionsProvider: DynamicOptionsProvider {
    func results() async throws -> IntentItemCollection<String> {
        let notes = SharedNoteStorage.loadNotes().sorted { $0.updatedAt > $1.updatedAt }
        var items: [IntentItem<String>] = notes.map { note in
            IntentItem(note.id.uuidString, title: LocalizedStringResource(stringLiteral: note.displayTitle))
        }
        items.append(IntentItem(SharedConstants.unassignedNoteID, title: "Sin nota asignada"))
        return IntentItemCollection(sections: [IntentItemSection(items: items)])
    }

    func defaultResult() async -> String? {
        SharedConstants.unassignedNoteID
    }
}

struct NoteWidgetConfigurationIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource { "Nota" }
    static var description: IntentDescription { "Elegí la nota que querés mostrar en este widget." }

    @Parameter(title: "Nota", default: "__sin_asignar__", optionsProvider: NoteOptionsProvider())
    var noteID: String

    /// Al agregar una instancia nueva, WidgetKit usa este init como configuración por defecto:
    /// asigna automáticamente una nota que ningún otro widget esté mostrando, para que
    /// muestre contenido sin tener que abrir el panel de configuración.
    init() {
        self.noteID = SharedNoteStorage.nextNoteIDForNewWidget()
    }

    init(noteID: String) {
        self.noteID = noteID
    }
}
