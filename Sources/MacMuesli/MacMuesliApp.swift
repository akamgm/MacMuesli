import SwiftUI
import AppKit

@main
struct MacMuesliApp: App {
    @StateObject private var store = SessionStore()
    @StateObject private var controller: SessionController

    // Hold a strong reference to the menu bar manager
    private let menuBarManager: MenuBarManager

    init() {
        let store = SessionStore()
        let ctrl = SessionController(store: store)
        _store = StateObject(wrappedValue: store)
        _controller = StateObject(wrappedValue: ctrl)
        menuBarManager = MenuBarManager(controller: ctrl)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environmentObject(controller)
                .frame(minWidth: 700, minHeight: 500)
                .onReceive(controller.$phase) { _ in
                    NotificationCenter.default.post(name: .muesliPhaseChanged, object: nil)
                }
        }
        .windowStyle(.titleBar)
        .commands {
            CommandGroup(after: .newItem) {
                Button("Start Recording") {
                    Task { await controller.startRecording() }
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])
                .disabled(controller.phase != .idle)

                Button("Stop Recording") {
                    Task { await controller.stopRecording() }
                }
                .keyboardShortcut("r", modifiers: [.command, .shift, .option])
                .disabled(controller.phase != .recording)
            }
        }

        Settings {
            SettingsView()
        }
    }
}
