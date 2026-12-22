import Foundation

/// The pages of the Thread panel, by their address under `/config/thread`.
public enum ThreadRoute: IntegrationPanelRoute {
    /// `/config/thread`, `/config/thread/dashboard`.
    case dashboard

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "thread") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("thread", "dashboard")
        }
    }
}
