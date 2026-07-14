import Foundation

/// How a reminder interrupts you when it fires.
enum InterruptionStyle: String, Codable, CaseIterable, Sendable, Identifiable {
    /// A soft, non-blocking nudge (routed through the system so Focus/DND
    /// suppress it automatically).
    case gentle
    /// A full-screen glass break overlay that asks you to actually pause.
    case enforced

    var id: String { rawValue }

    var label: String {
        switch self {
        case .gentle:   "Gentle"
        case .enforced: "Enforced"
        }
    }
}

/// A single configurable reminder.
///
/// Reminders are identified by a stable `UUID` so the user can add, remove, and
/// reorder as many as they like — not limited to the three built-in kinds. The
/// icon, content, cadence, and behavior are all stored on the reminder itself.
struct Reminder: Identifiable, Codable, Sendable, Equatable {
    let id: UUID
    var title: String
    var message: String
    /// SF Symbol name shown in lists and the overlay.
    var systemImage: String
    var isEnabled: Bool
    /// Cadence in seconds. Never below `minimumInterval`.
    var interval: TimeInterval
    var interruption: InterruptionStyle
    var isSoundEnabled: Bool

    /// Cadence floor: reminders must fire less often than once a minute.
    static let minimumInterval: TimeInterval = 60

    init(id: UUID = UUID(),
         title: String,
         message: String,
         systemImage: String,
         isEnabled: Bool = true,
         interval: TimeInterval,
         interruption: InterruptionStyle = .gentle,
         isSoundEnabled: Bool = true) {
        self.id = id
        self.title = title
        self.message = message
        self.systemImage = systemImage
        self.isEnabled = isEnabled
        self.interval = max(Self.minimumInterval, interval)
        self.interruption = interruption
        self.isSoundEnabled = isSoundEnabled
    }

    /// The style actually used when firing, after applying the global
    /// "never full-screen" override: when that override is on, any `enforced`
    /// reminder is degraded to `gentle` so nothing takes over the screen.
    func effectiveStyle(neverFullScreen: Bool) -> InterruptionStyle {
        if neverFullScreen && interruption == .enforced {
            return .gentle
        }
        return interruption
    }

    /// Build a reminder from one of the built-in presets.
    static func make(from kind: ReminderKind) -> Reminder {
        Reminder(
            title: kind.defaultTitle,
            message: kind.defaultMessage,
            systemImage: kind.systemImage,
            interval: kind.defaultInterval,
            // Stand benefits most from actually getting you up, so it defaults
            // to enforced; the others start gentle. All user-editable.
            interruption: kind == .stand ? .enforced : .gentle
        )
    }

    /// A blank reminder for the "add" flow.
    static func makeCustom() -> Reminder {
        Reminder(
            title: "New reminder",
            message: "",
            systemImage: "bell.fill",
            interval: 30 * 60,
            interruption: .gentle
        )
    }
}
