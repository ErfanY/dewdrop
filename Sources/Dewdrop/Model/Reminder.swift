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

/// A single configurable reminder. Content and cadence are user-editable; the
/// values start from `ReminderKind` placeholder defaults.
struct Reminder: Identifiable, Codable, Sendable, Equatable {
    var kind: ReminderKind
    var isEnabled: Bool
    /// Cadence in seconds.
    var interval: TimeInterval
    var interruption: InterruptionStyle
    var isSoundEnabled: Bool
    var title: String
    var message: String

    var id: ReminderKind { kind }

    init(kind: ReminderKind,
         isEnabled: Bool = true,
         interval: TimeInterval? = nil,
         interruption: InterruptionStyle = .gentle,
         isSoundEnabled: Bool = true,
         title: String? = nil,
         message: String? = nil) {
        self.kind = kind
        self.isEnabled = isEnabled
        self.interval = interval ?? kind.defaultInterval
        self.interruption = interruption
        self.isSoundEnabled = isSoundEnabled
        self.title = title ?? kind.defaultTitle
        self.message = message ?? kind.defaultMessage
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

    static func makeDefault(_ kind: ReminderKind) -> Reminder {
        // Stand is the one that benefits most from actually getting you up, so
        // it defaults to enforced; the others start gentle. All user-editable.
        Reminder(kind: kind, interruption: kind == .stand ? .enforced : .gentle)
    }
}
