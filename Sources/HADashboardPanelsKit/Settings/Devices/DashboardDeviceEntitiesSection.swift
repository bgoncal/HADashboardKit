import HADashboardUIKit
import SwiftUI

/// One card of a device's entities (`ha-device-entities-card`): the enabled ones with their
/// state, hidden ones said to be, and the disabled ones behind a "+2 disabled entities" row.
struct DashboardDeviceEntitiesSection: View {
    @Environment(\.dashboardPanelStrings) private var strings
    let title: String
    let entities: [ConfigEntity]
    @State private var showsDisabled = false

    var body: some View {
        let enabled = entities.filter { $0.disabledBy == nil }
        let disabled = entities.filter { $0.disabledBy != nil }
        Section(title) {
            ForEach(enabled) { entity in
                DashboardEntityStateRow(entityId: entity.entityId, fallbackName: entity.name ?? entity.originalName)
                    .badge(entity.isHidden ? Text(strings.config.entityHidden) : nil)
            }
            if !disabled.isEmpty {
                if showsDisabled {
                    ForEach(disabled) { entity in
                        DashboardEntityStateRow(
                            entityId: entity.entityId,
                            fallbackName: entity.name ?? entity.originalName
                        )
                    }
                }
                Button(
                    showsDisabled ? strings.config.entitiesShowLess : strings.config
                        .entitiesDisabled(disabled.count)
                ) {
                    withAnimation {
                        showsDisabled.toggle()
                    }
                }
            }
        }
    }
}

#Preview {
    List {
        DashboardDeviceEntitiesSection(
            title: "Controls",
            entities: [
                ConfigEntity(entityId: "light.ceiling", platform: "hue"),
                ConfigEntity(
                    entityId: "sensor.power",
                    originalName: "Power",
                    platform: "hue",
                    disabledBy: .integration
                ),
            ]
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
