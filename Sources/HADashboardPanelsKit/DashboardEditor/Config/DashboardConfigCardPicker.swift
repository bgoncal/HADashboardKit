import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Where a new card comes from (`hui-dialog-create-card`): the cards suggested for an entity of the
/// home, or every type of card there is.
struct DashboardConfigCardPicker: View {
    @EnvironmentObject private var editing: DashboardConfigEditing
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var model: DashboardCardPickerModel
    /// The card, and whether it was suggested for an entity, so that it needs no more editing.
    private let onPick: (HADashboardValue, Bool) -> Void

    init(
        context: DashboardContext,
        dashboard: HADashboardValue,
        onPick: @escaping (HADashboardValue, Bool) -> Void
    ) {
        self.init(
            model: DashboardCardPickerModel(context: context, dashboard: dashboard),
            onPick: onPick
        )
    }

    init(
        model: @autoclosure @escaping () -> DashboardCardPickerModel,
        onPick: @escaping (HADashboardValue, Bool) -> Void
    ) {
        _model = StateObject(wrappedValue: model())
        self.onPick = onPick
    }

    var body: some View {
        let words = context.strings.form.words
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                HATabGroup(
                    tabs: [
                        HATabItem(
                            id: DashboardCardPickerTab.entity.rawValue,
                            name: words.text("cardpicker.by_entity")
                        ),
                        HATabItem(id: DashboardCardPickerTab.card.rawValue, name: words.text("cardpicker.by_card")),
                    ],
                    selection: $model.tab
                )
                switch model.shownTab {
                case .entity: DashboardCardPickerEntities(model: model) { onPick($0, true) }
                case .card: DashboardCardPickerTypes(model: model) { onPick($0, false) }
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
        .scrollDismissesKeyboard(.interactively)
        .searchable(
            text: $model.search,
            prompt: words.text(
                model.shownTab == .entity ? "cardpicker.search_entities" : "edit_card.search_cards"
            )
        )
        .navigationTitle(words.text("edit_card.pick_card"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if let copied = editing.clipboard[.card] {
                    Button {
                        onPick(copied, false)
                    } label: {
                        Label(words.text("cardpicker.paste_card"), systemSymbol: .docOnClipboard)
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardConfigCardPicker(context: DashboardPanelsPreviewFixtures.context, dashboard: .null) { _, _ in }
    }
    .dashboardConfigPreview([:])
}
