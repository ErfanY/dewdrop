import SwiftUI

/// What the detail pane is showing.
private enum ConfigSelection: Hashable {
    case reminder(Reminder.ID)
    case general
}

/// The main configuration window.
///
/// A custom two-pane layout rather than `NavigationSplitView`: the split view
/// visibly shifts the detail pane to the far side when the sidebar collapses,
/// so we drive the sidebar width ourselves for a stable, jump-free toggle. The
/// sidebar is the glass navigation chrome (one glass layer); the detail pane is
/// clean, legible content.
struct MainWindowView: View {
    @Environment(AppState.self) private var appState
    @State private var selection: ConfigSelection = .general
    @State private var sidebarVisible = true

    private let sidebarWidth: CGFloat = 236

    var body: some View {
        HStack(spacing: 0) {
            if sidebarVisible {
                SidebarView(selection: $selection) {
                    withAnimation(.easeInOut(duration: 0.22)) { sidebarVisible = false }
                }
                .frame(width: sidebarWidth)
                .transition(.move(edge: .leading))
                Divider()
            }

            detail
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .overlay(alignment: .topLeading) {
                    if !sidebarVisible {
                        collapseToggle
                            .padding(10)
                    }
                }
        }
        .frame(minWidth: 720, minHeight: 480)
        .onAppear(perform: selectFirstIfNeeded)
    }

    private var collapseToggle: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.22)) { sidebarVisible.toggle() }
        } label: {
            Image(systemName: "sidebar.leading")
        }
        .buttonStyle(.borderless)
        .help(sidebarVisible ? "Hide sidebar" : "Show sidebar")
    }

    @ViewBuilder
    private var detail: some View {
        switch selection {
        case .reminder(let id):
            if appState.settings.reminders.contains(where: { $0.id == id }) {
                ReminderEditorView(id: id) {
                    // Navigate away first, then delete, so no view is left
                    // bound to a reminder that's about to disappear.
                    selection = .general
                    appState.removeReminder(id)
                }
                .id(id) // reset editor state when switching reminders
            } else {
                ContentUnavailableView("Reminder removed", systemImage: "bell.slash")
            }
        case .general:
            GeneralSettingsView()
        }
    }

    /// If nothing valid is selected (e.g. after deleting), fall back sensibly.
    private func selectFirstIfNeeded() {
        if case .reminder(let id) = selection,
           !appState.settings.reminders.contains(where: { $0.id == id }) {
            selection = .general
        }
    }
}

/// The glass sidebar: reminder list with add/remove, plus General.
private struct SidebarView: View {
    @Environment(AppState.self) private var appState
    @Binding var selection: ConfigSelection
    let collapse: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "drop.fill").foregroundStyle(.tint)
                Text("Dewdrop").font(.headline)
                Spacer()
                Button(action: collapse) {
                    Image(systemName: "sidebar.leading")
                }
                .buttonStyle(.borderless)
                .help("Hide sidebar")
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 10)

            ScrollView {
                VStack(alignment: .leading, spacing: 2) {
                    Text("REMINDERS")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.top, 6)
                        .padding(.bottom, 2)

                    ForEach(appState.settings.reminders) { reminder in
                        row(
                            title: reminder.title.isEmpty ? "Untitled" : reminder.title,
                            systemImage: reminder.systemImage,
                            enabled: reminder.isEnabled,
                            isSelected: selection == .reminder(reminder.id)
                        ) {
                            selection = .reminder(reminder.id)
                        }
                        .contextMenu {
                            Button("Delete", role: .destructive) {
                                delete(reminder.id)
                            }
                        }
                    }

                    Button(action: addReminder) {
                        Label("Add reminder", systemImage: "plus")
                            .font(.callout)
                            .foregroundStyle(.tint)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.plain)

                    Divider().padding(.vertical, 8).padding(.horizontal, 12)

                    row(
                        title: "General",
                        systemImage: "slider.horizontal.3",
                        enabled: true,
                        isSelected: selection == .general
                    ) {
                        selection = .general
                    }
                }
                .padding(.bottom, 12)
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(.regularMaterial)  // translucent glass chrome
    }

    private func row(title: String,
                     systemImage: String,
                     enabled: Bool,
                     isSelected: Bool,
                     action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .frame(width: 18)
                Text(title)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .foregroundStyle(enabled ? .primary : .secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 7)
                    .fill(isSelected ? AnyShapeStyle(.tint.opacity(0.22)) : AnyShapeStyle(.clear))
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
    }

    private func addReminder() {
        let id = appState.addReminder()
        selection = .reminder(id)
    }

    private func delete(_ id: Reminder.ID) {
        if selection == .reminder(id) { selection = .general }
        appState.removeReminder(id)
    }
}
