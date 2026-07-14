import Foundation

/// The production presenter.
///
///  - `enforced` → full-screen glass break overlay, unless a Focus/DND is
///    active, in which case it degrades to a gentle notification so it doesn't
///    take over the screen while you're heads-down.
///  - `gentle`   → handed to `onGentle`, which the app wires to system
///    notifications so Focus/DND suppress them automatically. Falls back to a
///    console log when no handler is set.
@MainActor
final class SystemPresenter: ReminderPresenter {
    private let overlay = BreakOverlayController()
    private let focusMonitor: FocusMonitor

    /// Delivers gentle nudges (system notifications). When nil, gentle fires
    /// are logged.
    var onGentle: ((Reminder) -> Void)?

    init(focusMonitor: FocusMonitor = FocusMonitor()) {
        self.focusMonitor = focusMonitor
    }

    func present(_ reminder: Reminder, style: InterruptionStyle) {
        switch style {
        case .enforced:
            if focusMonitor.isActive() {
                // Respect Focus: don't seize the screen — nudge quietly instead.
                deliverGentle(reminder)
            } else {
                overlay.show(for: reminder)
            }
        case .gentle:
            deliverGentle(reminder)
        }
    }

    private func deliverGentle(_ reminder: Reminder) {
        if let onGentle {
            onGentle(reminder)
        } else {
            let stamp = ISO8601DateFormatter().string(from: Date())
            print("[\(stamp)] gentle \(reminder.kind.rawValue): \(reminder.title)")
        }
    }
}
