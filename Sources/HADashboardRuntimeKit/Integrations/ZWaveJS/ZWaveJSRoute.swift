import Foundation

/// The pages of the Z-Wave panel, by their address under `/config/zwave_js`.
public enum ZWaveJSRoute: IntegrationPanelRoute {
    /// `/config/zwave_js`, `/config/zwave_js/dashboard`.
    case dashboard

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "zwave_js") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("zwave_js", "dashboard")
        }
    }
}
