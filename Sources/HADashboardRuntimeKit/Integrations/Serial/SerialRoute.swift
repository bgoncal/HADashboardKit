import Foundation

/// The page of the Serial panel: `/config/serial`.
public enum SerialRoute: IntegrationPanelRoute {
    /// `/config/serial` (`/config/serial/dashboard` is read as the same page).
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
        case .dashboard: IntegrationAddress.config("serial")
        }
    }
}
