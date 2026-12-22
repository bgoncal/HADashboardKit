import Foundation

/// The pages of the LoRaWAN panel, by their address under `/config/lorawan`.
public enum LoRaWANRoute: IntegrationPanelRoute {
    /// `/config/lorawan`, `/config/lorawan/dashboard`.
    case dashboard

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "lorawan") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("lorawan", "dashboard")
        }
    }
}
