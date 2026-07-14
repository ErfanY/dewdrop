import Foundation
import UserNotifications

/// Delivers gentle reminders as system notifications.
///
/// Routing gentle nudges through `UNUserNotificationCenter` is the crux of the
/// agreed Focus/DND strategy (option a): macOS automatically suppresses these
/// while a Focus or Do Not Disturb is active, so we get that behavior for free.
///
/// Two things are essential for the banners to actually appear:
///  1. Authorization must be requested (and granted).
///  2. A `UNUserNotificationCenterDelegate` must opt into *foreground*
///     presentation — otherwise macOS silently drops notifications whenever
///     Dewdrop is the active app (e.g. while its window is open). That was the
///     "gentle does nothing" bug.
///
/// `UNUserNotificationCenter.current()` traps in a process that isn't a real
/// app bundle (e.g. the raw `swift run` binary), so every entry point is guarded
/// on a bundle identifier being present. Outside a bundle this degrades to a
/// console log, which keeps development runs safe.
@MainActor
final class NotificationService: NSObject, UNUserNotificationCenterDelegate {
    private var isBundled: Bool { Bundle.main.bundleIdentifier != nil }

    func requestAuthorization() {
        guard isBundled else { return }
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        center.requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func post(_ reminder: Reminder) {
        guard isBundled else {
            let stamp = ISO8601DateFormatter().string(from: Date())
            print("[\(stamp)] gentle: \(reminder.title)")
            return
        }

        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.message
        if reminder.isSoundEnabled {
            content.sound = .default
        }

        let request = UNNotificationRequest(
            identifier: "dewdrop.\(reminder.id.uuidString)",
            content: content,
            trigger: nil // deliver immediately
        )
        UNUserNotificationCenter.current().add(request)
    }

    // MARK: - UNUserNotificationCenterDelegate

    /// Show gentle reminders even when Dewdrop is the foreground app. Without
    /// this, macOS suppresses banners for the active app.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound])
    }
}
