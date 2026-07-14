import Foundation

/// Drives when reminders fire.
///
/// Keeps a per-kind "next fire" clock and, on each tick, fires any reminder
/// whose time has arrived — subject to a gate the owner supplies (used later
/// for pause / idle / snooze). Firing resolves the effective interruption
/// style (applying the global never-full-screen override) and hands it to the
/// presenter.
///
/// Tick granularity is 1s, which is plenty for minute-scale cadences and keeps
/// the popover countdowns fresh. The loop is a cancellable main-actor `Task`
/// rather than a `Timer`, which avoids Swift 6 sendability friction.
@MainActor
final class ReminderScheduler {
    /// Supplies the current settings on demand.
    private let settingsProvider: () -> Settings
    /// Returns true when firing is currently allowed (not paused/snoozed/etc.).
    /// The engine stays agnostic about *why* it might be gated.
    private let fireGate: () -> Bool
    /// Current user-idle seconds (keyboard/mouse inactivity).
    private let idleProvider: () -> TimeInterval
    private let presenter: ReminderPresenter
    private let now: () -> Date

    /// Idle beyond this many seconds means "away": reminders don't fire, and
    /// any that come due are silently re-armed so time away counts toward the
    /// next break.
    var awayThreshold: TimeInterval = 90

    private var nextFire: [ReminderKind: Date] = [:]
    private var loop: Task<Void, Never>?

    /// Exposed so surfaces (popover) can show "next reminder in …".
    private(set) var nextFireDates: [ReminderKind: Date] = [:]

    /// Invoked whenever the schedule changes (arm / reschedule), so the owner
    /// can mirror it into observable state for the UI.
    var onSchedule: (([ReminderKind: Date]) -> Void)?

    init(settingsProvider: @escaping () -> Settings,
         fireGate: @escaping () -> Bool,
         idleProvider: @escaping () -> TimeInterval = { 0 },
         presenter: ReminderPresenter,
         now: @escaping () -> Date = { Date() }) {
        self.settingsProvider = settingsProvider
        self.fireGate = fireGate
        self.idleProvider = idleProvider
        self.presenter = presenter
        self.now = now
    }

    func start() {
        guard loop == nil else { return }
        rescheduleAll()
        loop = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                self?.tick()
            }
        }
    }

    func stop() {
        loop?.cancel()
        loop = nil
    }

    /// Recompute every reminder's next fire from now. Call when settings change
    /// materially (interval edits, enable/disable).
    func rescheduleAll() {
        let settings = settingsProvider()
        let base = now()
        var updated: [ReminderKind: Date] = [:]
        for reminder in settings.reminders where reminder.isEnabled {
            // Preserve an existing schedule if the interval is unchanged so a
            // settings save doesn't reset a running countdown; otherwise arm
            // fresh from now.
            if let existing = nextFire[reminder.kind],
               existing > base,
               existing.timeIntervalSince(base) <= reminder.interval {
                updated[reminder.kind] = existing
            } else {
                updated[reminder.kind] = base.addingTimeInterval(reminder.interval)
            }
        }
        nextFire = updated
        nextFireDates = updated
        onSchedule?(nextFireDates)
    }

    /// Push a reminder's next fire out by its full interval from now (used
    /// after it fires, and can be reused for snooze).
    func arm(_ kind: ReminderKind, interval: TimeInterval) {
        let next = now().addingTimeInterval(interval)
        nextFire[kind] = next
        nextFireDates[kind] = next
        onSchedule?(nextFireDates)
    }

    /// Push every reminder's next fire out to at least `date` (used for a
    /// global snooze so nothing fires during the quiet window).
    func deferAll(until date: Date) {
        for kind in nextFire.keys {
            if let existing = nextFire[kind], existing < date {
                nextFire[kind] = date
                nextFireDates[kind] = date
            }
        }
        onSchedule?(nextFireDates)
    }

    private func tick() {
        guard fireGate() else { return }
        let settings = settingsProvider()
        let current = now()
        let away = idleProvider() >= awayThreshold

        for reminder in settings.reminders where reminder.isEnabled {
            guard let due = nextFire[reminder.kind] else {
                arm(reminder.kind, interval: reminder.interval)
                continue
            }
            if current >= due {
                if away {
                    // User is away: credit the time and re-arm without firing,
                    // so they aren't nagged the moment they return.
                    arm(reminder.kind, interval: reminder.interval)
                } else {
                    let style = reminder.effectiveStyle(neverFullScreen: settings.neverFullScreen)
                    presenter.present(reminder, style: style)
                    arm(reminder.kind, interval: reminder.interval)
                }
            }
        }
    }
}
