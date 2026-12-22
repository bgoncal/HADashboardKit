import Foundation

/// The pages of the MQTT panel, by their address under `/config/mqtt` (`mqtt-config-router.ts`).
public enum MQTTRoute: IntegrationPanelRoute {
    /// `/config/mqtt`, `/config/mqtt/dashboard`.
    case dashboard
    /// `/config/mqtt/visualization`: the map of what MQTT set up.
    case visualization

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "mqtt") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        case ["visualization"]: self = .visualization
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("mqtt", "dashboard")
        case .visualization: IntegrationAddress.config("mqtt", "visualization")
        }
    }
}
