import SwiftUI
import AppKit

struct EditorBackground: View {
    var body: some View {
        Color.white.ignoresSafeArea()
    }
}

/// Configura la ventana del editor: fondo blanco, título oculto, arrastrable desde el fondo
/// y terminación de la app al cerrar la ventana (como ⌘Q).
struct EditorWindowConfigurator: NSViewRepresentable {
    final class Coordinator {
        var configuredWindow: NSWindow?
        var closeObserver: NSObjectProtocol?
        var didRequestTermination = false

        deinit {
            if let closeObserver {
                NotificationCenter.default.removeObserver(closeObserver)
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            configure(view.window, coordinator: context.coordinator)
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            configure(nsView.window, coordinator: context.coordinator)
        }
    }

    private func configure(_ window: NSWindow?, coordinator: Coordinator) {
        guard let window, coordinator.configuredWindow !== window else { return }
        coordinator.configuredWindow = window

        window.title = "Editar nota"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.minSize = NSSize(width: 440, height: 440)
        window.backgroundColor = .white
        window.appearance = NSAppearance(named: .aqua)
        window.setFrameAutosaveName("ApuntesMDEditor")

        if let previous = coordinator.closeObserver {
            NotificationCenter.default.removeObserver(previous)
        }
        coordinator.closeObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification,
            object: window,
            queue: .main
        ) { [weak coordinator] _ in
            guard let coordinator, !coordinator.didRequestTermination else { return }
            coordinator.didRequestTermination = true
            DispatchQueue.main.async {
                NSApp.terminate(nil)
            }
        }
    }
}
