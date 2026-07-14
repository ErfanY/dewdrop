import SwiftUI

/// Editor for a single reminder. Binds directly into `AppState.settings`, so
/// edits persist and reschedule automatically.
struct ReminderEditorView: View {
    @Environment(AppState.self) private var appState
    let id: Reminder.ID
    let index: Int

    /// Curated SF Symbols so custom reminders stay visually distinct without
    /// risking invalid symbol names.
    private static let iconChoices = [
        "drop.fill", "eye", "figure.stand", "figure.walk",
        "cup.and.saucer.fill", "lungs.fill", "hand.raised.fill", "bell.fill",
        "moon.fill", "sparkles", "heart.fill", "cross.case.fill",
    ]

    var body: some View {
        @Bindable var state = appState
        let reminder = state.settings.reminders[index]

        Form {
            Section {
                Toggle("Enabled", isOn: $state.settings.reminders[index].isEnabled)
            }

            Section("Content") {
                Picker("Icon", selection: $state.settings.reminders[index].systemImage) {
                    ForEach(Self.iconChoices, id: \.self) { name in
                        Image(systemName: name).tag(name)
                    }
                }
                TextField("Title", text: $state.settings.reminders[index].title)
                    .multilineTextAlignment(.trailing)
                TextField("Message", text: $state.settings.reminders[index].message, axis: .vertical)
                    .multilineTextAlignment(.trailing)
                    .lineLimit(2...4)
            }

            Section("Schedule") {
                intervalRow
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

            Section {
                Button("Delete Reminder", role: .destructive) {
                    appState.removeReminder(id)
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .formStyle(.grouped)
    }

    /// "Remind every  [H] h  [M] m" — direct entry plus steppers, right-aligned.
    private var intervalRow: some View {
        LabeledContent("Remind every") {
            HStack(spacing: 6) {
                TextField("", value: hoursBinding, format: .number)
                    .labelsHidden()
                    .multilineTextAlignment(.trailing)
                    .frame(width: 40)
                    .textFieldStyle(.roundedBorder)
                Stepper("", value: hoursBinding, in: 0...23).labelsHidden()
                Text("h").foregroundStyle(.secondary)

                TextField("", value: minutesBinding, format: .number)
                    .labelsHidden()
                    .multilineTextAlignment(.trailing)
                    .frame(width: 40)
                    .textFieldStyle(.roundedBorder)
                Stepper("", value: minutesBinding, in: 0...59).labelsHidden()
                Text("m").foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Interval bindings (seconds <-> hours/minutes, clamped)

    private var totalSeconds: TimeInterval {
        appState.settings.reminders[index].interval
    }

    private func setInterval(hours: Int, minutes: Int) {
        let clampedHours = min(23, max(0, hours))
        let clampedMinutes = min(59, max(0, minutes))
        let seconds = TimeInterval(clampedHours * 3600 + clampedMinutes * 60)
        appState.settings.reminders[index].interval = max(Reminder.minimumInterval, seconds)
    }

    private var hoursBinding: Binding<Int> {
        Binding(
            get: { Int(totalSeconds) / 3600 },
            set: { setInterval(hours: $0, minutes: (Int(totalSeconds) % 3600) / 60) }
        )
    }

    private var minutesBinding: Binding<Int> {
        Binding(
            get: { (Int(totalSeconds) % 3600) / 60 },
            set: { setInterval(hours: Int(totalSeconds) / 3600, minutes: $0) }
        )
    }
}
