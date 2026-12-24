import SwiftUI

/// One row of an entities card: the app's side of the frontend's `hui-*-entity-row` family.
///
/// A row that can be switched gets a switch; every other row reads its state.
struct DashboardEntityRowView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let row: HADashboardEntityRow

    init(row: HADashboardEntityRow, entity: DashboardEntityObservable) {
        self.row = row
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        HAEntityRow(
            name: presenter.text(row.name, defaultParts: [], entityId: row.entity, entity: state)
                ?? presenter.name(entityId: row.entity, entity: state),
            icon: presenter.icon(entityId: row.entity, entity: state, override: row.icon),
            color: presenter.color(entity: state),
            onTap: { context.run(
                row.tapAction,
                entityId: row.entity,
                fallback: .moreInfo(entityId: nil),
                doubleTap: row.doubleTapAction
            ) }
        ) {
            if let toggle = DashboardEntityRowToggle(entity: state) {
                toggle
            } else {
                Text(state.map(presenter.stateText) ?? context.strings.entityNotFound)
                    .haSecondaryText()
            }
        }
        .haHoldAction(context.hold(row.holdAction, entityId: row.entity))
    }
}

#Preview {
    if let row = HADashboardEntitiesCard(value: ["entities": ["light.ceiling"]]).entityRows.first {
        DashboardEntityRowView(
            row: row,
            entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
        )
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
