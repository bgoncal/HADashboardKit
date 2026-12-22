import Foundation

/// The pages of the Zigbee panel, by their address under `/config/zha`.
public enum ZHARoute: IntegrationPanelRoute {
    /// `/config/zha`, `/config/zha/dashboard`.
    case dashboard

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "zha") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("zha", "dashboard")
        }
    }
}
