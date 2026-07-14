import SwiftUI

/// Editor for a single reminder, resolved by `id` (never by array position).
///
/// Positional indexing is unsafe here: deleting a reminder shrinks the array,
/// and any binding still holding a stale index would read out of bounds and
/// crash. Every control instead looks the reminder up by id on each access and
/// guards against it being gone.
struct ReminderEditorView: View {
    @Environment(AppState.self) private var appState
    let id: Reminder.ID
    /// Called when the user deletes this reminder, so the parent can navigate
    /// away before the reminder disappears.
    let onDelete: () -> Void

    /// Curated SF Symbols so custom reminders stay visually distinct without
    /// risking invalid symbol names.
    private static let iconChoices = [
        "drop.fill", "eye", "figure.stand", "figure.walk",
        "cup.and.saucer.fill", "lungs.fill", "hand.raised.fill", "bell.fill",
        "moon.fill", "sparkles", "heart.fill", "cross.case.fill",
    ]

    var body: some View {
        guard let reminder = appState.settings.reminders.first(where: { $0.id == id }) else {
            return AnyView(ContentUnavailableView("Reminder removed", systemImage: "bell.slash"))
        }

        return AnyView(
            Form {
                Section {
                    Toggle("Enabled", isOn: binding(\.isEnabled, default: false))
                }

                Section("Content") {
                    Picker("Icon", selection: binding(\.systemImage, default: "bell.fill")) {
                        ForEach(Self.iconChoices, id: \.self) { name in
                            Image(systemName: name).tag(name)
                        }
                    }
                    TextField("Title", text: binding(\.title, default: ""))
                        .multilineTextAlignment(.trailing)
                    TextField("Message", text: binding(\.message, default: ""), axis: .vertical)
                        .multilineTextAlignment(.trailing)
                        .lineLimit(2...4)
                }

                Section("Schedule") {
                    intervalRow
                }

                Section("When it fires") {
                    Picker("Style", selection: binding(\.interruption, default: .gentle)) {
                        ForEach(InterruptionStyle.allCases) { style in
                            Text(style.label).tag(style)
                        }
                    }
                    .pickerStyle(.segmented)

                    if reminder.interruption == .enforced && appState.settings.neverFullScreen {
                        Label("“Never full-screen” is on, so this will show as a gentle nudge.",
                              systemImage: "info.circle")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }

                    Toggle("Play sound", isOn: binding(\.isSoundEnabled, default: true))
                }

                Section {
                    Button("Delete Reminder", role: .destructive, action: onDelete)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
            .formStyle(.grouped)
        )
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

    // MARK: - Bounds-safe, id-based bindings

    /// A two-way binding to a reminder property that resolves by id on every
    /// access, so it can never touch a stale array index.
    private func binding<Value>(_ keyPath: WritableKeyPath<Reminder, Value>,
                                default def: Value) -> Binding<Value> {
        Binding(
            get: { appState.settings.reminders.first(where: { $0.id == id })?[keyPath: keyPath] ?? def },
            set: { newValue in
                guard let index = appState.settings.reminders.firstIndex(where: { $0.id == id }) else { return }
                appState.settings.reminders[index][keyPath: keyPath] = newValue
            }
        )
    }

    private var totalSeconds: TimeInterval {
        appState.settings.reminders.first(where: { $0.id == id })?.interval ?? Reminder.minimumInterval
    }

    private func setInterval(hours: Int, minutes: Int) {
        let seconds = TimeInterval(min(23, max(0, hours)) * 3600 + min(59, max(0, minutes)) * 60)
        guard let index = appState.settings.reminders.firstIndex(where: { $0.id == id }) else { return }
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
