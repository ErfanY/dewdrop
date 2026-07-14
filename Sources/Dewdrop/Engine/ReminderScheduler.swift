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
    /// Returns true when firing is currently allowed (not paused/idle/etc.).
    /// The engine stays agnostic about *why* it might be gated.
    private let fireGate: () -> Bool
    private let presenter: ReminderPresenter
    private let now: () -> Date

    private var nextFire: [ReminderKind: Date] = [:]
    private var loop: Task<Void, Never>?

    /// Exposed so surfaces (popover) can show "next reminder in …".
    private(set) var nextFireDates: [ReminderKind: Date] = [:]

    /// Invoked whenever the schedule changes (arm / reschedule), so the owner
    /// can mirror it into observable state for the UI.
    var onSchedule: (([ReminderKind: Date]) -> Void)?

    init(settingsProvider: @escaping () -> Settings,
         fireGate: @escaping () -> Bool,
         presenter: ReminderPresenter,
         now: @escaping () -> Date = { Date() }) {
        self.settingsProvider = settingsProvider
        self.fireGate = fireGate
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

    private func tick() {
        guard fireGate() else { return }
        let settings = settingsProvider()
        let current = now()

        for reminder in settings.reminders where reminder.isEnabled {
            guard let due = nextFire[reminder.kind] else {
                arm(reminder.kind, interval: reminder.interval)
                continue
            }
            if current >= due {
                let style = reminder.effectiveStyle(neverFullScreen: settings.neverFullScreen)
                presenter.present(reminder, style: style)
                arm(reminder.kind, interval: reminder.interval)
            }
        }
    }
}
