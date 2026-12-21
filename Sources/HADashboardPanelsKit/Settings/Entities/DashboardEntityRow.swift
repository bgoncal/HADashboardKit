import HADashboardUIKit
import SwiftUI

/// A row of the entities table, as a phone shows it: the entity's icon and name, its id, its
/// device and area, and its status when it is not simply available.
struct DashboardEntityRow: View {
    @EnvironmentObject private var context: DashboardContext
    let row: EntitiesTableRow
    /// What the status column says, `nil` for an available entity.
    let status: String?

    var body: some View {
        let entity = context.states.entity(row.entityId)
        DashboardConfigRow(
            title: row.name,
            lines: [
                row.entityId,
                [row.deviceName ?? row.integrationName, row.areaName].compactMap { $0 }
                    .joined(separator: DashboardEntityPresenter.separator),
            ],
            isDimmed: row.isDisabled || row.isUnavailable
        ) {
            DashboardConfigIcon(icon: context.presenter.icon(entityId: row.entityId, entity: entity))
        } trailing: {
            if let status {
                Text(status)
                    .font(.subheadline)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
        }
    }
}

#Preview {
    List {
        DashboardEntityRow(
            row: EntitiesTableRow(entityId: "light.ceiling", name: "Ceiling light", integrationName: "Philips Hue"),
            status: nil
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
