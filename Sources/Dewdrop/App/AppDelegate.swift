import AppKit

/// Owns process-level behavior that SwiftUI scenes don't express directly:
///
///  - Dock behavior "ii": the app shows a Dock icon while the main window is
///    open (`.regular`) and retreats to a pure menu-bar resident when the
///    window closes (`.accessory`). Reopening the window brings the Dock icon
///    back.
///  - Quit only from the menu bar: closing the last window must never
///    terminate the app.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

    func applicationDidFinishLaunching(_ notification: Notification) {
        let center = NotificationCenter.default
        // Any event that can change which windows are visible triggers a
        // re-evaluation of the activation policy.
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
    /// popover and the future break overlay are borderless/untitled panels, so
    /// they don't count as "the main window."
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
