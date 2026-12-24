import SwiftUI
import AppKit
import WidgetKit

extension Notification.Name {
    static let showUserManual = Notification.Name("ApuntesMD.showUserManual")
}

@main
struct ApuntesMDApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = NoteStore()

    var body: some Scene {
        Window("ApuntesMD", id: "editor") {
            EditorView()
                .environmentObject(store)
                .onAppear {
                    appDelegate.onOpenURL = { url in
                        store.open(url: url)
                    }
                    appDelegate.onWillTerminate = {
                        store.flushWidgetReload()
                    }
                    appDelegate.flushPendingURLs()
                }
                .onOpenURL { url in
                    store.open(url: url)
                }
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
        .defaultSize(width: 560, height: 640)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Nueva nota") {
                    store.addNote()
                }
                .keyboardShortcut("n", modifiers: .command)
            }
            CommandGroup(after: .importExport) {
                Button("Exportar como .md…") {
                    store.exportSelectedNote()
                }
                .keyboardShortcut("e", modifiers: .command)
            }
            CommandGroup(replacing: .help) {
                Button("Manual de usuario") {
                    NotificationCenter.default.post(name: .showUserManual, object: nil)
                }
                .keyboardShortcut("?", modifiers: .command)
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var onOpenURL: ((URL) -> Void)?
    var onWillTerminate: (() -> Void)?
    private var pendingURLs: [URL] = []

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            if let handler = onOpenURL {
                handler(url)
            } else {
                pendingURLs.append(url)
            }
        }
    }

    func flushPendingURLs() {
        guard let handler = onOpenURL else { return }
        let urls = pendingURLs
        pendingURLs.removeAll()
        for url in urls {
            handler(url)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationWillTerminate(_ notification: Notification) {
        onWillTerminate?()
    }
}
