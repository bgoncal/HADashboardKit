import Foundation
import HADashboardUIKit

/// The home the previews and tests of the integrations' panels are drawn over: the settings
/// pages' fixture home, administered by its user, with the protocols' integrations loaded.
@MainActor
public enum DashboardIntegrationsPreviewFixtures {
    /// The integrations the fixture server has loaded, besides the settings pages' own.
    public static let components: Set<String> = [
        "zha", "zwave_js", "matter", "thread", "otbr", "bluetooth", "mqtt", "usb", "modbus", "lorawan",
        "radio_frequency", "infrared", "esphome",
    ]

    /// What the fixture server calls the parts of the panels it names itself.
    public static let translations: [String: String] = [
        "component.zha.config_panel.zha_alarm_options.title": "Alarm control panel options",
        "component.zha.config_panel.zha_alarm_options.alarm_master_code": "Master code",
        "component.zha.config_panel.zha_alarm_options.alarm_failed_tries": "Failed tries before triggering",
        "component.zha.config_panel.zha_alarm_options.alarm_arm_requires_code": "Code required to arm",
    ]

    public static let hass: HomeAssistantSnapshot = {
        var hass = DashboardConfigPreviewFixtures.hass
        hass.components.formUnion(components)
        hass.user = DashboardUser(id: "user", name: "Bruno", isAdmin: true)
        return hass
    }()

    /// A context over this home, in UTC. Taps go nowhere.
    public static let context: DashboardContext = {
        let context = DashboardContext(
            hass: hass,
            states: DashboardStateStore(entities: DashboardConfigPreviewFixtures.states),
            describer: DashboardPreviewFixtures.describer,
            wording: DashboardWording(
                userData: ["language": "en", "time_zone": "server"],
                translations: DashboardConfigPreviewFixtures.translations.merging(translations) { first, _ in first },
                timeZone: DashboardPanelsPreviewFixtures.timeZone
            )
        )
        context.connectRenderer()
        return context
    }()

    /// A preview host over this home.
    public static func host() -> DashboardPanelsPreviewHost {
        DashboardPanelsPreviewHost(context: context)
    }
}
