import SwiftUI

/// App-wide behavior that isn't specific to one reminder.
struct GeneralSettingsView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var state = appState

        Form {
            Section("Interruptions") {
                Toggle("Never full-screen", isOn: Binding(
                    get: { state.settings.neverFullScreen },
                    set: { appState.setNeverFullScreen($0) }
                ))
                Text("Degrades every enforced reminder to a gentle nudge, so nothing takes over your screen. Useful during demos, screen-sharing, or calls.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Section("How Dewdrop behaves") {
                LabeledContent("When you step away") {
                    Text("Pauses automatically")
                        .foregroundStyle(.secondary)
                }
                LabeledContent("During a Focus / Do Not Disturb") {
                    Text("Stays quiet")
                        .foregroundStyle(.secondary)
                }
                LabeledContent("Activity tracking") {
                    Text("None — fully local")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("General")
    }
}
