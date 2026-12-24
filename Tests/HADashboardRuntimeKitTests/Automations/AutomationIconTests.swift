@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// The icon each row of the editors leads with (`ha-service-icon`, `ha-trigger-icon`,
/// `ha-condition-icon`).
@MainActor struct AutomationIconTests {
    private func context() -> DashboardContext {
        var describer = DashboardEntityDescriber()
        describer.domainIcon = { $0 == .light ? .lightbulbIcon : .bookmarkIcon }
        return DashboardContext(
            hass: HomeAssistantSnapshot(),
            states: DashboardStateStore(entities: []),
            describer: describer
        )
    }

    @Test func aTypeOfHomeAssistantsOwnHasItsIcon() {
        let context = context()
        #expect(context.automationIcon(AutomationElement(kind: .trigger, value: ["trigger": "sun"]))
            == .weatherSunnyIcon)
        #expect(context.automationIcon(AutomationElement(kind: .condition, value: ["condition": "zone"]))
            == .mapMarkerRadiusIcon)
        #expect(context.automationIcon(AutomationElement(kind: .action, value: ["delay": 5])) == .timerOutlineIcon)
        #expect(context.automationIcon(AutomationElement(kind: .unknown, value: [:])) == nil)
    }

    @Test func anActionHasTheServersIconElseItsIntegrations() {
        let context = context()
        let turnOn = AutomationElement(kind: .action, value: ["action": "light.turn_on"])
        #expect(context.automationIcon(turnOn) == .lightbulbIcon)
        context.automationWords.addIcons(.services, answer: [
            "resources": ["light": ["turn_on": ["service": "mdi:lightbulb-on"]]],
        ])
        #expect(context.automationIcon(turnOn) == .lightbulbOnIcon)
        // An action that is not chosen yet has the icon of the type.
        #expect(context.automationIcon(AutomationElement(kind: .action, value: ["action": ""])) == .roomServiceIcon)
    }

    @Test func anIntegrationsOwnTriggerHasTheServersIconElseItsIntegrations() {
        let context = context()
        let turnedOn = AutomationElement(kind: .trigger, value: ["trigger": "light.turned_on"])
        let isOn = AutomationElement(kind: .condition, value: ["condition": "light.is_on"])
        #expect(context.automationIcon(turnedOn) == .lightbulbIcon)
        #expect(context.automationIcon(isOn) == .lightbulbIcon)
        context.automationWords.addIcons(.triggers, answer: [
            "resources": ["light": ["turned_on": ["trigger": "mdi:lightbulb-on"]]],
        ])
        #expect(context.automationIcon(turnedOn) == .lightbulbOnIcon)
        #expect(context.automationIcon(isOn) == .lightbulbIcon)
    }
}
