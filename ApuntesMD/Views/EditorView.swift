import SwiftUI
import AppKit
import UniformTypeIdentifiers

private struct ColorPreset: Identifiable {
    let name: String
    let hex: String
    var id: String { hex }
}

struct EditorView: View {
    @EnvironmentObject private var store: NoteStore
    @StateObject private var editorBridge = MarkdownEditorBridge()
    @State private var showPreview = false
    @State private var showDeleteConfirmation = false
    @State private var showManual = false
    @State private var hexColor = "#e11"
    @State private var showColorWheel = false
    @State private var showIconPicker = false
    @FocusState private var titleFocused: Bool

    private let ink = Color.black.opacity(0.86)
    private let colorPresets: [ColorPreset] = [
        ColorPreset(name: "Rojo", hex: "#e11"),
        ColorPreset(name: "Naranja", hex: "#f80"),
        ColorPreset(name: "Amarillo", hex: "#cc0"),
        ColorPreset(name: "Verde", hex: "#2a7"),
        ColorPreset(name: "Azul", hex: "#07f"),
        ColorPreset(name: "Violeta", hex: "#75f"),
        ColorPreset(name: "Gris", hex: "#666")
    ]

    var body: some View {
        VStack(spacing: 0) {
            header
            tabBar
            if showsStyleRibbon {
                styleRibbon
            }
            separator
            content
            separator
            footer
        }
        .frame(minWidth: 440, minHeight: 440)
        .background(EditorBackground())
        .preferredColorScheme(.light)
        .background(EditorWindowConfigurator())
        .sheet(isPresented: $showManual) {
            UserManualView()
        }
        .sheet(isPresented: $showIconPicker) {
            IconPickerView(
                onSelect: { name, mono in
                    let directive = mono ? "icon-mono" : "icon"
                    editorBridge.insertAtCursor("<!--\(directive):\(name)-->")
                    showIconPicker = false
                },
                onPickFromDisk: { mono in
                    showIconPicker = false
                    let directive = mono ? "icon-mono" : "icon"
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        pickFile(directive: directive, title: "Elegir icono", prompt: "Insertar icono")
                    }
                }
            )
        }
        .onReceive(NotificationCenter.default.publisher(for: .showUserManual)) { _ in
            showManual = true
        }
        .confirmationDialog(
            "¿Eliminar esta nota?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Eliminar", role: .destructive) {
                store.deleteSelectedNote()
                showPreview = false
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Los widgets que mostraban esta nota van a mostrar el aviso para elegir otra.")
        }
    }

    // MARK: - Cabecera

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "note.text")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.black.opacity(0.42))

            TextField(
                "Título de la nota",
                text: Binding(
                    get: { store.selectedTitle },
                    set: { store.renameSelected(title: $0) }
                )
            )
            .textFieldStyle(.plain)
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(ink)
            .focused($titleFocused)

            Button {
                showIconPicker = true
            } label: {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.black.opacity(showPreview ? 0.2 : 0.55))
                    .frame(width: 26, height: 26)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(showPreview)
            .help("Insertar icono")

            Button {
                pickFile(directive: "grafico", title: "Elegir gráfico o imagen", prompt: "Insertar gráfico")
            } label: {
                Image(systemName: "photo")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.black.opacity(showPreview ? 0.2 : 0.55))
                    .frame(width: 26, height: 26)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(showPreview)
            .help("Insertar gráfico o imagen desde el disco")

            Button {
                showDeleteConfirmation = true
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.black.opacity(store.notes.count > 1 ? 0.55 : 0.18))
                    .frame(width: 26, height: 26)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(store.notes.count <= 1)
            .help("Eliminar la nota actual")
        }
        .padding(.horizontal, 18)
        .padding(.top, 36)
        .padding(.bottom, 8)
    }

    // MARK: - Lengüetas

    private var tabBar: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(store.notes) { note in
                        tabItem(note)
                            .id(note.id)
                    }

                    Button {
                        store.addNote()
                        showPreview = false
                        titleFocused = false
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 10.5, weight: .bold))
                            .foregroundStyle(.black.opacity(0.65))
                            .frame(width: 24, height: 24)
                            .background(Color.black.opacity(0.05), in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help("Nueva nota (⌘N)")
                    .padding(.leading, 2)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollIndicators(.hidden)
            .onChange(of: store.selectedID) { _, newValue in
                guard let newValue else { return }
                withAnimation(.easeOut(duration: 0.18)) {
                    proxy.scrollTo(newValue, anchor: .center)
                }
            }
        }
    }

    @ViewBuilder
    private func tabItem(_ note: Note) -> some View {
        let isSelected = note.id == store.selectedID

        Button {
            store.selectNote(note.id)
        } label: {
            Text(note.displayTitle)
                .font(.system(size: 12.5, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(.black.opacity(isSelected ? 0.86 : 0.52))
                .lineLimit(1)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(isSelected ? Color.black.opacity(0.08) : Color.clear)
                )
                .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            TapGesture(count: 2).onEnded {
                store.selectNote(note.id)
                titleFocused = true
            }
        )
        .contextMenu {
            Button("Renombrar") {
                store.selectNote(note.id)
                titleFocused = true
            }
        }
        .help("Doble clic para renombrar en el campo de título")
    }

    // MARK: - Cinta de estilos para la selección

    private var showsStyleRibbon: Bool {
        !showPreview && editorBridge.selectedRange.length > 0
    }

    private var hexIsValid: Bool {
        ColorMarkdown.normalizedHex(hexColor) != nil
    }

    private var styleRibbon: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                Text("Estilos:")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.black.opacity(0.45))

                formatButton("Negrita") {
                    editorBridge.wrapSelection(prefix: "**", suffix: "**")
                }
                formatButton("Cursiva") {
                    editorBridge.wrapSelection(prefix: "*", suffix: "*")
                }
                formatButton("Tachado") {
                    editorBridge.wrapSelection(prefix: "~~", suffix: "~~")
                }
                formatButton("Código") {
                    editorBridge.wrapSelection(prefix: "`", suffix: "`")
                }

                Rectangle()
                    .fill(Color.black.opacity(0.12))
                    .frame(width: 1, height: 18)
                    .padding(.horizontal, 2)

                Text("Color:")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.black.opacity(0.45))

                ForEach(colorPresets) { preset in
                    Button {
                        applyColor(preset.hex)
                    } label: {
                        Circle()
                            .fill(ColorMarkdown.color(fromHex: preset.hex) ?? .black)
                            .frame(width: 16, height: 16)
                            .overlay(
                                Circle()
                                    .strokeBorder(Color.black.opacity(0.18), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .help("\(preset.name) (\(preset.hex))")
                }

                Button {
                    showColorWheel = true
                } label: {
                    Image(systemName: "paintpalette")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.black.opacity(0.68))
                        .frame(width: 24, height: 22)
                        .background(Color.black.opacity(0.07), in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help("Selector visual de color (círculo RGB)")
                .popover(isPresented: $showColorWheel, arrowEdge: .bottom) {
                    ColorWheelPicker(hexColor: $hexColor) { hex in
                        applyColor(hex)
                    }
                }

                TextField("#e11", text: $hexColor)
                    .textFieldStyle(.plain)
                    .font(.system(size: 11.5, design: .monospaced))
                    .foregroundStyle(.black.opacity(0.82))
                    .frame(width: 62)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .strokeBorder(hexIsValid ? Color.black.opacity(0.12) : Color.red.opacity(0.6), lineWidth: 1)
                    )
                    .onSubmit {
                        applyColor(hexColor)
                    }

                Button("Aplicar color") {
                    applyColor(hexColor)
                }
                .buttonStyle(.plain)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.black.opacity(hexIsValid ? 0.78 : 0.28))
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(Color.black.opacity(hexIsValid ? 0.07 : 0.03), in: Capsule())
                .disabled(!hexIsValid)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .scrollIndicators(.hidden)
        .background(Color.black.opacity(0.03))
    }

    private func formatButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.black.opacity(0.72))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                .contentShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
        .buttonStyle(.plain)
        .help("Aplicar \(title.lowercased()) al texto seleccionado")
    }

    private func applyColor(_ raw: String) {
        guard let hex = ColorMarkdown.normalizedHex(raw) else { return }
        hexColor = hex
        editorBridge.applyColor(hex)
    }

    private func pickFile(directive: String, title: String, prompt: String) {
        let panel = NSOpenPanel()
        panel.title = title
        panel.prompt = prompt
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        var allowed: [UTType] = [.image]
        if let svg = UTType(filenameExtension: "svg") {
            allowed.append(svg)
        }
        panel.allowedContentTypes = allowed

        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard let filename = SharedNoteStorage.importAsset(from: url) else {
            let alert = NSAlert()
            alert.messageText = "No se pudo importar el archivo"
            alert.informativeText = "Revisá los permisos del archivo e intentá de nuevo."
            alert.alertStyle = .warning
            alert.runModal()
            return
        }
        editorBridge.insertAtCursor("<!--\(directive):\(filename)-->")
    }

    // MARK: - Contenido

    @ViewBuilder
    private var content: some View {
        if let note = store.selectedNote {
            if showPreview {
                MarkdownPreview(markdown: note.content)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            } else {
                ZStack(alignment: .topLeading) {
                    MarkdownTextView(
                        text: Binding(
                            get: { store.content(for: note.id) },
                            set: { store.updateContent($0, for: note.id) }
                        ),
                        noteID: note.id,
                        bridge: editorBridge
                    )
                    if note.content.isEmpty {
                        Text("Escribí en Markdown…")
                            .font(.system(size: 13.5, design: .monospaced))
                            .foregroundStyle(.black.opacity(0.28))
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                            .allowsHitTesting(false)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        } else {
            Spacer()
        }
    }

    // MARK: - Pie

    private var footer: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 10.5))
                .foregroundStyle(Color.green.opacity(0.85))
            Text("Guardado")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.black.opacity(0.5))

            Text("· \(store.notes.count) \(store.notes.count == 1 ? "nota" : "notas")")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.black.opacity(0.32))

            Spacer()

            Text(statsText)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.black.opacity(0.36))

            Button {
                store.exportSelectedNote()
            } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.black.opacity(0.58))
                    .frame(width: 28, height: 24)
                    .background(Color.black.opacity(0.05), in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .help("Exportar como .md — clásico o extendido (⌘E)")
            .padding(.leading, 4)

            Button {
                showManual = true
            } label: {
                Image(systemName: "questionmark.circle")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.black.opacity(0.55))
                    .frame(width: 28, height: 24)
                    .background(Color.black.opacity(0.05), in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .help("Manual de usuario (⌘?)")

            modeToggle
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
    }

    private var modeToggle: some View {
        HStack(spacing: 2) {
            modeButton(icon: "pencil", active: !showPreview, help: "Editar Markdown") {
                showPreview = false
            }
            modeButton(icon: "eye", active: showPreview, help: "Vista previa") {
                showPreview = true
            }
        }
        .padding(2)
        .background(Color.black.opacity(0.06), in: Capsule())
    }

    private func modeButton(icon: String, active: Bool, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(.black.opacity(active ? 0.82 : 0.38))
                .frame(width: 26, height: 20)
                .background(active ? Color.black.opacity(0.10) : Color.clear, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .help(help)
    }

    private var statsText: String {
        guard let note = store.selectedNote else { return "" }
        let text = note.content
        let words = text.split { $0.isWhitespace || $0.isNewline }.count
        let characters = text.count
        let wordLabel = words == 1 ? "palabra" : "palabras"
        let charLabel = characters == 1 ? "carácter" : "caracteres"
        return "\(words) \(wordLabel) · \(characters) \(charLabel)"
    }

    private var separator: some View {
        Rectangle()
            .fill(Color.black.opacity(0.08))
            .frame(height: 1)
    }
}
