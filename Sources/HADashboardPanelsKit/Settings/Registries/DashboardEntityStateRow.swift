import HADashboardUIKit
import SwiftUI

/// An entity as the settings' pages list it beside a device or an area: its icon, its name and
/// its state. A tap opens its details, over the page, as the frontend's state rows do.
struct DashboardEntityStateRow: View {
    @EnvironmentObject private var context: DashboardContext
    let entityId: String
    /// The name to give it when it has no state to take one from.
    var fallbackName: String?

    var body: some View {
        let entity = context.states.entity(entityId)
        Button {
            context.perform(.moreInfo(entityId: entityId))
        } label: {
            DashboardConfigRow(
                title: entity
                    .map { context.presenter.name(entityId: entityId, entity: $0) } ?? fallbackName ?? entityId,
                isDimmed: entity == nil
            ) {
                DashboardConfigIcon(icon: context.presenter.icon(entityId: entityId, entity: entity))
            } trailing: {
                if let entity {
                    Text(context.presenter.stateText(entity))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .lineLimit(1)
                }
            }
        }
        .tint(Color(uiColor: .label))
    }
}

#Preview {
    List {
        DashboardEntityStateRow(entityId: "light.ceiling")
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
