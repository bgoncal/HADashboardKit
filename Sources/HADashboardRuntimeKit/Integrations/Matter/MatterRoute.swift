import Foundation

/// The pages of the Matter panel, by their address under `/config/matter`.
public enum MatterRoute: IntegrationPanelRoute {
    /// `/config/matter`, `/config/matter/dashboard`.
    case dashboard

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "matter") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("matter", "dashboard")
        }
    }
}
