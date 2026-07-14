import AppKit
import SwiftUI

/// Presents and dismisses the enforced-break overlay across all screens.
///
/// One overlay window per display so a multi-monitor setup is fully covered;
/// dismissing (via Skip/Done, or the safety timeout) tears them all down.
@MainActor
final class BreakOverlayController {
    private var windows: [BreakOverlayWindow] = []
    private var safetyTimeout: Task<Void, Never>?

    /// Longest an overlay stays up if the user never interacts, so a forgotten
    /// break can never trap the screen indefinitely.
    private let maxDuration: Duration = .seconds(120)

    var isShowing: Bool { !windows.isEmpty }

    func show(for reminder: Reminder) {
        // Don't stack overlays if one is already up.
        guard !isShowing else { return }

        if reminder.isSoundEnabled {
            Chime.play()
        }

        for screen in NSScreen.screens {
            let window = BreakOverlayWindow(screen: screen)
            let root = BreakOverlayView(reminder: reminder) { [weak self] in
                self?.dismiss()
            }
            let host = NSHostingView(rootView: root)
            host.frame = window.contentLayoutRect
            host.autoresizingMask = [.width, .height]
            window.contentView = host
            windows.append(window)
            window.orderFrontRegardless()
        }

        // Bring the first window to key so keyboard shortcuts are received.
        windows.first?.makeKey()
        NSApp.activate(ignoringOtherApps: true)

        safetyTimeout?.cancel()
        safetyTimeout = Task { [weak self] in
            try? await Task.sleep(for: self?.maxDuration ?? .seconds(120))
            if !Task.isCancelled { self?.dismiss() }
        }
    }

    func dismiss() {
        safetyTimeout?.cancel()
        safetyTimeout = nil
        let closing = windows
        windows.removeAll()
        guard !closing.isEmpty else { return }

        // Restrained fade-out, then remove the windows.
        NSAnimationContext.runAnimationGroup { context in
            context.duration = GlassTokens.fade
            for window in closing {
                window.animator().alphaValue = 0
            }
        }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(GlassTokens.fade))
            for window in closing {
                window.orderOut(nil)
            }
        }
    }
}
