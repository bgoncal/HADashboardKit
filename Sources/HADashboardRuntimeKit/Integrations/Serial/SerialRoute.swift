import Foundation

/// The pages of the Serial panel, by their address under `/config/serial`.
public enum SerialRoute: IntegrationPanelRoute {
    /// `/config/serial`, `/config/serial/dashboard`.
    case dashboard

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "serial") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("serial", "dashboard")
        }
    }
}
