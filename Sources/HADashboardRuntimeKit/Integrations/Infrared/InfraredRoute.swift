import Foundation

/// The pages of the infrared panel, by their address under `/config/infrared`
/// (`infrared-config-dashboard-router.ts`).
public enum InfraredRoute: IntegrationPanelRoute {
    /// `/config/infrared`, `/config/infrared/dashboard`.
    case dashboard
    /// `/config/infrared/devices`.
    case devices

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "infrared") else {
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
        case .dashboard: IntegrationAddress.config("infrared", "dashboard")
        case .devices: IntegrationAddress.config("infrared", "devices")
        }
    }
}
