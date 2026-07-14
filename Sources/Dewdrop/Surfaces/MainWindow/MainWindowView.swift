import SwiftUI

/// Sidebar selection for the configuration window.
private enum ConfigSection: Hashable {
    case reminder(ReminderKind)
    case general
}

/// The main configuration window.
///
/// A split view: the sidebar is the glass navigation chrome (Liquid Glass's
/// intended home), and the detail pane holds clean, legible forms for editing.
/// One dominant glass layer, content kept readable.
struct MainWindowView: View {
    @Environment(AppState.self) private var appState
    @State private var selection: ConfigSection? = .reminder(.hydrate)

    var body: some View {
        NavigationSplitView {
            sidebar
                .navigationSplitViewColumnWidth(min: 200, ideal: 220, max: 260)
        } detail: {
            detail
        }
        .frame(minWidth: 720, minHeight: 460)
    }

    private var sidebar: some View {
        List(selection: $selection) {
            Section("Reminders") {
                ForEach(appState.settings.reminders) { reminder in
                    Label(reminder.title, systemImage: reminder.kind.systemImage)
                        .tag(ConfigSection.reminder(reminder.kind))
                        .foregroundStyle(reminder.isEnabled ? .primary : .secondary)
                }
            }
            Section {
                Label("General", systemImage: "slider.horizontal.3")
                    .tag(ConfigSection.general)
            }
        }
        .listStyle(.sidebar)
    }

    @ViewBuilder
    private var detail: some View {
        switch selection {
        case .reminder(let kind):
            if let index = appState.settings.reminders.firstIndex(where: { $0.kind == kind }) {
                ReminderEditorView(index: index)
                    .id(kind) // reset editor state when switching reminders
            } else {
                ContentUnavailableView("Not found", systemImage: "questionmark")
            }
        case .general:
            GeneralSettingsView()
        case .none:
            ContentUnavailableView("Select a reminder", systemImage: "drop.fill")
        }
    }
}
