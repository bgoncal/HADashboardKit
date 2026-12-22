import Foundation

/// The pages of the Infrared panel, by their address under `/config/infrared`.
public enum InfraredRoute: IntegrationPanelRoute {
    /// `/config/infrared`, `/config/infrared/dashboard`.
    case dashboard

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "infrared") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("infrared", "dashboard")
        }
    }
}
