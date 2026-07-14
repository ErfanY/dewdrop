import AppKit

/// Owns process-level behavior that SwiftUI scenes don't express directly:
///
///  - The shared `AppState` (so the menu bar and the main window share one
///    instance).
///  - The main configuration window, presented at launch and re-openable from
///    the popover via `AppState.showMainWindow`.
///  - Dock behavior "ii": Dock icon while the main window is on screen
///    (`.regular`); menu-bar-only when it's closed (`.accessory`).
///  - Quit only from the menu bar: closing the window never terminates.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let appState = AppState()
    private var mainWindowController: MainWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let controller = MainWindowController(appState: appState)
        mainWindowController = controller
        appState.showMainWindow = { [weak controller] in controller?.show() }

        let center = NotificationCenter.default
        for name in [
            NSWindow.didBecomeKeyNotification,
            NSWindow.didResignKeyNotification,
            NSWindow.willCloseNotification,
            NSWindow.didMiniaturizeNotification,
            NSWindow.didDeminiaturizeNotification,
        ] {
            center.addObserver(self,
                               selector: #selector(windowVisibilityChanged),
                               name: name,
                               object: nil)
        }

        // Present the main window at launch (Dock icon + window visible).
        controller.show()
        updateActivationPolicy()
    }

    /// Never terminate just because the last window closed — Dewdrop lives on
    /// in the menu bar until explicitly quit from there.
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    @objc private func windowVisibilityChanged(_ notification: Notification) {
        // `willClose` fires before the window leaves the list, so defer the
        // check to the next runloop tick to read settled state.
        Task { @MainActor [weak self] in
            self?.updateActivationPolicy()
        }
    }

    /// Dock icon iff a real (titled) window is on screen. The MenuBarExtra
    /// popover and the break overlay are borderless/untitled, so they don't
    /// count as "the main window."
    private func updateActivationPolicy() {
        let hasVisibleMainWindow = NSApp.windows.contains { window in
            window.isVisible
                && !window.isMiniaturized
                && window.styleMask.contains(.titled)
        }

        let desired: NSApplication.ActivationPolicy = hasVisibleMainWindow ? .regular : .accessory
        guard NSApp.activationPolicy() != desired else { return }

        NSApp.setActivationPolicy(desired)
        if desired == .regular {
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}
