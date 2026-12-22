import Foundation

/// The pages of the Matter panel, by their address under `/config/matter` (`matter-config-panel`).
public enum MatterRoute: IntegrationPanelRoute {
    /// `/config/matter`, `/config/matter/dashboard`.
    case dashboard
    /// `/config/matter/add`: the add-device dialog, opened over the dashboard.
    case add
    /// `/config/matter/options`.
    case options
    /// `/config/matter/visualization`.
    case visualization

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "matter") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        case ["add"]: self = .add
        case ["options"]: self = .options
        case ["visualization"]: self = .visualization
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("matter", "dashboard")
        case .add: IntegrationAddress.config("matter", "add")
        case .options: IntegrationAddress.config("matter", "options")
        case .visualization: IntegrationAddress.config("matter", "visualization")
        }
    }
}
