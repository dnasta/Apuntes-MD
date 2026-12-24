import SwiftUI

struct UserManualView: View {
    @Environment(\.dismiss) private var dismiss

    private let manualText: String

    init() {
        if let url = Bundle.main.url(forResource: "MANUAL_DE_USUARIO", withExtension: "md"),
           let text = try? String(contentsOf: url, encoding: .utf8) {
            manualText = text
        } else {
            manualText = """
            # Manual de usuario

            No se encontró `MANUAL_DE_USUARIO.md` dentro de los recursos de la aplicación.
            """
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "book")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.black.opacity(0.55))
                Text("Manual de usuario")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.black.opacity(0.86))
                Spacer()
                Button("Cerrar") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)

            Rectangle()
                .fill(Color.black.opacity(0.08))
                .frame(height: 1)

            MarkdownPreview(markdown: manualText)
                .background(Color.white)
        }
        .frame(minWidth: 620, idealWidth: 760, minHeight: 520, idealHeight: 700)
        .background(Color.white)
        .preferredColorScheme(.light)
    }
}
