import Foundation

/// The pages of the MQTT panel, by their address under `/config/mqtt`.
public enum MQTTRoute: IntegrationPanelRoute {
    /// `/config/mqtt`, `/config/mqtt/dashboard`.
    case dashboard

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "mqtt") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("mqtt", "dashboard")
        }
    }
}
