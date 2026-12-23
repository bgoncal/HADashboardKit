import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The dialog of a card (`hui-dialog-edit-card`): its form or its YAML under how it looks. A new card is
/// picked first (`hui-dialog-create-card`); one suggested for an entity goes on the dashboard as it is.
struct DashboardItemEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var model: DashboardEditorModel
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var editing: DashboardConfigEditing
    @State private var isPicking: Bool
    /// What the user started from: the card as it is saved, or as it was picked.
    @State private var original: HADashboardValue
    @State private var asksToLeave = false
    @State private var sources = DashboardSelectorSources()

    private let item: DashboardEditorItem

    init(item: DashboardEditorItem, model: DashboardEditorModel, services: DashboardConfigServices) {
        let value = item.value ?? [:]
        self.item = item
        _original = State(initialValue: value)
        _isPicking = State(initialValue: item.value == nil)
        _editing = StateObject(wrappedValue: DashboardConfigEditing(
            root: value,
            grid: DashboardConfigGridPlace(card: item.path, in: model.document),
            dashboard: model.document.raw,
            strings: model.strings,
            clipboard: model.clipboard,
            services: services
        ))
    }

    var body: some View {
        NavigationStack {
            Group {
                if isPicking {
                    DashboardConfigCardPicker(context: context, dashboard: editing.dashboard, onPick: pick)
                } else {
                    editor
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton {
                        if isChanged {
                            asksToLeave = true
                        } else {
                            dismiss()
                        }
                    }
                }
            }
        }
        .environment(\.dashboardSelectorViews, .dashboardConfig)
        .environment(\.dashboardSelectorSources, sources)
        .task {
            sources = await editing.services.selectorSources()
        }
        .environmentObject(editing)
        .interactiveDismissDisabled(isChanged)
        .alert(model.strings.unsavedChanges, isPresented: $asksToLeave) {
            Button(model.strings.leave, role: .destructive) {
                dismiss()
            }
            Button(model.strings.stay, role: .cancel) {}
        } message: {
            Text(model.strings.confirmCancel)
        }
    }

    private var editor: some View {
        DashboardConfigEditorPage(
            kind: .card,
            value: $editing.root,
            title: DashboardConfigTitle.card(editing.root, words: context.strings.form.words),
            context: context,
            isRoot: true
        )
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                ConfirmButton(model.strings.save) {
                    save(editing.root)
                }
                .disabled(editing.hasProblem || !item.isNew && !isChanged)
            }
        }
    }

    private var isChanged: Bool {
        editing.hasProblem && original["type"]?.stringValue?.isEmpty == false || editing.root != original
    }

    private func pick(_ card: HADashboardValue, isSuggestion: Bool) {
        if isSuggestion {
            save(card)
        } else {
            original = card
            editing.root = card
            isPicking = false
        }
    }

    private func save(_ card: HADashboardValue) {
        model.save(card, as: item)
        dismiss()
    }
}

#Preview {
    let host = DashboardEditorDemoFixtures.host()
    DashboardItemEditorSheet(
        item: DashboardEditorItem(
            kind: .card,
            path: DashboardConfigPath(string: "views/0/sections/0/cards/1"),
            isNew: false,
            value: ["type": "tile", "entity": "light.ceiling"]
        ),
        model: DashboardEditorDemoFixtures.model(host: host),
        services: DashboardConfigServices(host: host)
    )
    .dashboardEditorPreview()
}
