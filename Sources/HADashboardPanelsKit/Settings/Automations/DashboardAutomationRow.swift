import HADashboardUIKit
import SwiftUI

/// A row of the automations, scenes or scripts page: the entity's icon and name, when it last
/// ran and where it is, and what the page lets do from the row: an automation's switch, a
/// scene's Activate, a script's Run.
struct DashboardAutomationRow: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let kind: ConfigAutomationKind
    let row: AutomationsTableRow

    private var lastRun: String {
        let label = kind == .scene ? strings.config.lastActivated : strings.config.lastTriggered
        guard let date = row.lastTriggered else {
            return "\(label): \(strings.config.never)"
        }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = context.presenter.language
        return "\(label): \(formatter.localizedString(for: date, relativeTo: Date()))"
    }

    var body: some View {
        let entity = context.states.entity(row.entityId)
        DashboardConfigRow(
            title: row.name,
            lines: [lastRun, row.areaName].compactMap { $0 },
            isDimmed: !row.isEnabled || row.isUnavailable
        ) {
            DashboardConfigIcon(icon: context.presenter.icon(entityId: row.entityId, entity: entity))
        } trailing: {
            switch kind {
            case .automation:
                Toggle(strings.config.automationEnabled, isOn: Binding(
                    get: { row.isEnabled },
                    set: { context.setPower($0, entityId: row.entityId) }
                ))
                .labelsHidden()
                .disabled(row.isUnavailable)
            case .scene:
                Button(strings.config.activateScene) {
                    context.callService(domain: .scene, service: .turnOn, entityId: row.entityId)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .disabled(row.isUnavailable)
            case .script:
                Button(strings.config.runScript) {
                    context.callService(domain: .script, service: .turnOn, entityId: row.entityId)
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .disabled(row.isUnavailable)
            }
        }
    }
}

#Preview {
    List {
        DashboardAutomationRow(
            kind: .automation,
            row: AutomationsTableRow(entityId: "automation.morning_lights", name: "Morning lights", areaName: "Kitchen")
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
