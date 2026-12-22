import Foundation

/// An option of the Zigbee integration the options page edits, by its key in the `zha_options`
/// section, in the page's order.
public enum ZHAOption: String, CaseIterable, Sendable {
    case enableIdentifyOnJoin = "enable_identify_on_join"
    case defaultLightTransition = "default_light_transition"
    case enhancedLightTransition = "enhanced_light_transition"
    case lightTransitioningFlag = "light_transitioning_flag"
    case groupMembersAssumeState = "group_members_assume_state"
    case considerUnavailableMains = "consider_unavailable_mains"
    case considerUnavailableBattery = "consider_unavailable_battery"
    case enableMainsStartupPolling = "enable_mains_startup_polling"

    /// What a switch shows when the server holds no value for it.
    public var defaultBool: Bool {
        switch self {
        case .enhancedLightTransition: false
        default: true
        }
    }

    /// What a number shows when the server holds no value for it.
    public var defaultNumber: Double {
        switch self {
        case .considerUnavailableMains: Double(ZHAConfiguration.defaultMainsTimeout)
        case .considerUnavailableBattery: Double(ZHAConfiguration.defaultBatteryTimeout)
        default: 0
        }
    }
}
