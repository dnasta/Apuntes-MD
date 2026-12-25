import SwiftUI
import AppKit

struct IconPickerView: View {
    @Environment(\.dismiss) private var dismiss

    let onSelect: (String, Bool) -> Void
    let onPickFromDisk: (Bool) -> Void

    @State private var searchText = ""
    @State private var monochrome = false
    private let iconNames = GraphicMarkdown.bootstrapIconNames()
    private let columns = [GridItem(.adaptive(minimum: 64), spacing: 6)]

    private var filteredNames: [String] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return iconNames }
        return iconNames.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.black.opacity(0.55))
                VStack(alignment: .leading, spacing: 1) {
                    Text("Elegir icono")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.black.opacity(0.86))
                    Text("\(iconNames.count) iconos · Bootstrap Icons 1.13.2 (licencia MIT)")
                        .font(.system(size: 10.5))
                        .foregroundStyle(.black.opacity(0.45))
                }
                Spacer()
                Button {
                    monochrome.toggle()
                } label: {
                    Label(
                        monochrome ? "Ver en color" : "Ver en blanco y negro",
                        systemImage: monochrome ? "paintpalette.fill" : "circle.lefthalf.filled"
                    )
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(.black.opacity(0.75))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.06), in: Capsule())
                }
                .buttonStyle(.plain)
                .help("Alternar la vista previa de los iconos entre color y blanco y negro")

                Button {
                    onPickFromDisk(monochrome)
                } label: {
                    Label("Agregar icono desde disco…", systemImage: "folder")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(.black.opacity(0.75))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.black.opacity(0.06), in: Capsule())
                }
                .buttonStyle(.plain)
                .help("Elegir un archivo SVG, PNG o JPEG del disco e insertarlo como icono")

                Button("Cerrar") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)

            Rectangle()
                .fill(Color.black.opacity(0.08))
                .frame(height: 1)

            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.black.opacity(0.4))
                TextField("Buscar icono por nombre…", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12.5))
                    .foregroundStyle(.black.opacity(0.82))
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.black.opacity(0.3))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Color.black.opacity(0.04), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            if filteredNames.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 24))
                        .foregroundStyle(.black.opacity(0.3))
                    Text("No se encontraron iconos")
                        .font(.system(size: 13))
                        .foregroundStyle(.black.opacity(0.5))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 6) {
                        ForEach(filteredNames, id: \.self) { name in
                            Button {
                                onSelect(name, monochrome)
                                dismiss()
                            } label: {
                                VStack(spacing: 4) {
                                    if let image = GraphicMarkdown.iconImage(named: name, pointSize: 24, mono: monochrome) {
                                        Image(nsImage: image)
                                            .frame(width: 26, height: 26)
                                    } else {
                                        Image(systemName: "questionmark.square.dashed")
                                            .frame(width: 26, height: 26)
                                            .foregroundStyle(.black.opacity(0.3))
                                    }
                                    Text(name)
                                        .font(.system(size: 8.5))
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                        .foregroundStyle(.black.opacity(0.55))
                                        .frame(maxWidth: .infinity)
                                }
                                .padding(.vertical, 6)
                                .padding(.horizontal, 3)
                                .frame(height: 58)
                                .background(Color.black.opacity(0.03), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                                .contentShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .help(name)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 14)
                }
            }
        }
        .frame(minWidth: 640, idealWidth: 780, minHeight: 480, idealHeight: 620)
        .background(Color.white)
        .preferredColorScheme(.light)
    }
}
