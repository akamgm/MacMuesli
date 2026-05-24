import SwiftUI
import AppKit

/// NSStatusItem menu bar icon — shows record/stop and opens the main window.
final class MenuBarManager {
    private var statusItem: NSStatusItem?
    private weak var controller: SessionController?

    init(controller: SessionController) {
        self.controller = controller
        setup()
    }

    private func setup() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        guard let button = statusItem?.button else { return }
        button.image = NSImage(systemSymbolName: "waveform", accessibilityDescription: "MacMuesli")
        button.target = self
        button.action = #selector(toggleMenu)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(phaseChanged),
            name: .muesliPhaseChanged,
            object: nil
        )
    }

    @MainActor @objc private func toggleMenu() {
        let menu = NSMenu()
        if controller?.isRecording == true {
            menu.addItem(NSMenuItem(
                title: "Stop Recording",
                action: #selector(stopRecording),
                keyEquivalent: ""
            ))
        } else {
            menu.addItem(NSMenuItem(
                title: "Start Recording",
                action: #selector(startRecording),
                keyEquivalent: ""
            ))
        }
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(
            title: "Open MacMuesli",
            action: #selector(openMainWindow),
            keyEquivalent: ""
        ))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(
            title: "Quit",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        ))

        for item in menu.items {
            item.target = self
        }

        // Use the menu property (popUpMenu deprecated since 10.14)
        statusItem?.menu = menu
        statusItem?.button?.performClick(nil)
        statusItem?.menu = nil
    }

    @objc private func startRecording() {
        NSApp.activate(ignoringOtherApps: true)
        Task { @MainActor [weak self] in
            await self?.controller?.startRecording()
        }
    }

    @objc private func stopRecording() {
        Task { @MainActor [weak self] in
            await self?.controller?.stopRecording()
        }
    }

    @objc private func openMainWindow() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.windows.first?.makeKeyAndOrderFront(nil)
    }

    @objc private func phaseChanged() {
        DispatchQueue.main.async { [weak self] in
            guard let self, let button = self.statusItem?.button else { return }
            let isRecording = self.controller?.isRecording ?? false
            button.image = NSImage(
                systemSymbolName: isRecording ? "waveform.circle.fill" : "waveform",
                accessibilityDescription: isRecording ? "Recording" : "MacMuesli"
            )
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        if let item = statusItem {
            NSStatusBar.system.removeStatusItem(item)
        }
    }
}

extension Notification.Name {
    static let muesliPhaseChanged = Notification.Name("MacMuesliPhaseChanged")
}
