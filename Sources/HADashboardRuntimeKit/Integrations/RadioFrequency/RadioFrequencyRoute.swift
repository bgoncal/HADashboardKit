import Foundation

/// The pages of the radio frequency panel, by their address under `/config/radio-frequency`
/// (`radio-frequency-config-dashboard-router.ts`).
public enum RadioFrequencyRoute: IntegrationPanelRoute {
    /// `/config/radio-frequency`, `/config/radio-frequency/dashboard`.
    case dashboard
    /// `/config/radio-frequency/devices`.
    case devices

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "radio-frequency") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        case ["devices"]: self = .devices
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("radio-frequency", "dashboard")
        case .devices: IntegrationAddress.config("radio-frequency", "devices")
        }
    }
}
