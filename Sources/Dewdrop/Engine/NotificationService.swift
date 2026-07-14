import Foundation
import UserNotifications

/// Delivers gentle reminders as system notifications.
///
/// Routing gentle nudges through `UNUserNotificationCenter` is the crux of the
/// agreed Focus/DND strategy (option a): macOS automatically suppresses these
/// while a Focus or Do Not Disturb is active, so we get that behavior for free.
///
/// `UNUserNotificationCenter.current()` traps in a process that isn't a real
/// app bundle (e.g. the raw `swift run` binary), so every entry point is guarded
/// on a bundle identifier being present. Outside a bundle this degrades to a
/// console log, which keeps development runs safe.
@MainActor
final class NotificationService {
    private var isBundled: Bool { Bundle.main.bundleIdentifier != nil }

    func requestAuthorization() {
        guard isBundled else { return }
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func post(_ reminder: Reminder) {
        guard isBundled else {
            let stamp = ISO8601DateFormatter().string(from: Date())
            print("[\(stamp)] gentle \(reminder.kind.rawValue): \(reminder.title)")
            return
        }

        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.message
        if reminder.isSoundEnabled {
            content.sound = .default
        }

        let request = UNNotificationRequest(
            identifier: "dewdrop.\(reminder.kind.rawValue).\(UUID().uuidString)",
            content: content,
            trigger: nil // deliver immediately
        )
        UNUserNotificationCenter.current().add(request)
    }
}
