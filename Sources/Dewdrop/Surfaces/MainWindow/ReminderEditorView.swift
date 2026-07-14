import SwiftUI

/// Editor for a single reminder. Binds directly into `AppState.settings`, so
/// edits persist and reschedule automatically. Content wording and cadence are
/// the user's to set — this just provides the controls.
struct ReminderEditorView: View {
    @Environment(AppState.self) private var appState
    let index: Int

    var body: some View {
        @Bindable var state = appState
        let reminder = state.settings.reminders[index]

        Form {
            Section {
                Toggle("Enabled", isOn: $state.settings.reminders[index].isEnabled)
            }

            Section("Content") {
                TextField("Title", text: $state.settings.reminders[index].title)
                TextField("Message", text: $state.settings.reminders[index].message, axis: .vertical)
                    .lineLimit(2...4)
            }

            Section("Schedule") {
                Stepper(value: intervalMinutes, in: 1...240) {
                    LabeledContent("Remind every") {
                        Text("\(Int(reminder.interval / 60)) min")
                            .monospacedDigit()
                    }
                }
            }

            Section("When it fires") {
                Picker("Style", selection: $state.settings.reminders[index].interruption) {
                    ForEach(InterruptionStyle.allCases) { style in
                        Text(style.label).tag(style)
                    }
                }
                .pickerStyle(.segmented)

                if reminder.interruption == .enforced && state.settings.neverFullScreen {
                    Label("“Never full-screen” is on, so this will show as a gentle nudge.",
                          systemImage: "info.circle")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                Toggle("Play sound", isOn: $state.settings.reminders[index].isSoundEnabled)
            }
        }
        .formStyle(.grouped)
        .navigationTitle(reminder.title.isEmpty ? reminder.kind.defaultTitle : reminder.title)
    }

    /// Bridges the seconds-based interval to a minutes Stepper.
    private var intervalMinutes: Binding<Int> {
        @Bindable var state = appState
        return Binding(
            get: { Int(state.settings.reminders[index].interval / 60) },
            set: { state.settings.reminders[index].interval = TimeInterval(max(1, $0) * 60) }
        )
    }
}
