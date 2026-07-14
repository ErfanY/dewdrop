import SwiftUI

/// Contents of the menu-bar popover (window-style MenuBarExtra).
///
/// Quick runtime controls: live per-reminder status with next-fire countdown,
/// enable toggles, pause-all, snooze, the global "never full-screen" switch,
/// plus open window and quit. Full editing lives in the main configuration
/// window.
struct MenuBarContentView: View {
    @Environment(\.openWindow) private var openWindow
    @Environment(AppState.self) private var appState

    private var isQuieted: Bool {
        appState.isPausedAll || (appState.snoozedUntil.map { Date() < $0 } ?? false)
    }

    var body: some View {
        @Bindable var state = appState

        VStack(alignment: .leading, spacing: 12) {
            header

            Divider()

            VStack(spacing: 10) {
                ForEach(appState.settings.reminders) { reminder in
                    ReminderRow(reminder: reminder,
                                nextFire: appState.nextFireDate(for: reminder.kind),
                                quieted: isQuieted)
                }
            }

            Divider()

            controls(state: state)

            Divider()

            Button {
                openWindow(id: WindowID.main)
            } label: {
                Label("Open Dewdrop", systemImage: "gearshape")
            }

            Button(role: .destructive) {
                NSApplication.shared.terminate(nil)
            } label: {
                Label("Quit Dewdrop", systemImage: "power")
            }
        }
        .buttonStyle(.plain)
        .toggleStyle(.switch)
        .controlSize(.small)
        .padding(16)
        .frame(width: 300)
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "drop.fill")
                .foregroundStyle(.tint)
            Text("Dewdrop")
                .font(.headline)
            Spacer()
            if isQuieted {
                Text(appState.statusSummary)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private func controls(state: AppState) -> some View {
        // Snooze / resume.
        if appState.snoozedUntil.map({ Date() < $0 }) ?? false {
            Button {
                appState.resume()
            } label: {
                Label("Resume now", systemImage: "play.fill")
            }
        } else {
            Menu {
                Button("15 minutes") { appState.snoozeAll(for: 15 * 60) }
                Button("30 minutes") { appState.snoozeAll(for: 30 * 60) }
                Button("1 hour") { appState.snoozeAll(for: 60 * 60) }
            } label: {
                Label("Snooze all", systemImage: "moon.zzz")
            }
        }

        Toggle("Pause all reminders", isOn: Binding(
            get: { state.isPausedAll },
            set: { appState.setPausedAll($0) }
        ))
        Toggle("Never full-screen", isOn: Binding(
            get: { state.settings.neverFullScreen },
            set: { appState.setNeverFullScreen($0) }
        ))
        .help("Degrades every enforced reminder to a gentle nudge so nothing takes over your screen.")
    }
}

/// One reminder line in the popover: icon, title, live "next in …", and an
/// enable toggle.
private struct ReminderRow: View {
    let reminder: Reminder
    let nextFire: Date?
    let quieted: Bool

    @Environment(AppState.self) private var appState

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: reminder.kind.systemImage)
                .frame(width: 20)
                .foregroundStyle(reminder.isEnabled && !quieted ? .primary : .secondary)

            VStack(alignment: .leading, spacing: 1) {
                Text(reminder.title)
                    .font(.callout)
                    .lineLimit(1)
                statusLine
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Toggle("", isOn: Binding(
                get: { reminder.isEnabled },
                set: { appState.setEnabled(reminder.kind, $0) }
            ))
            .labelsHidden()
        }
    }

    @ViewBuilder private var statusLine: some View {
        if !reminder.isEnabled {
            Text("Off")
        } else if quieted {
            Text(appState.statusSummary)
        } else if let nextFire {
            // Live-updating relative countdown.
            TimelineView(.periodic(from: .now, by: 1)) { _ in
                Text("Next \(relative(to: nextFire))")
            }
        } else {
            Text("Scheduling…")
        }
    }

    private func relative(to date: Date) -> String {
        let remaining = max(0, Int(date.timeIntervalSinceNow))
        if remaining >= 60 {
            let m = remaining / 60
            let s = remaining % 60
            return s == 0 ? "in \(m)m" : "in \(m)m \(s)s"
        }
        return "in \(remaining)s"
    }
}
