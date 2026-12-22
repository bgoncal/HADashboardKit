import Foundation

/// The pages of the Radio frequency panel, by their address under `/config/radio-frequency`.
public enum RadioFrequencyRoute: IntegrationPanelRoute {
    /// `/config/radio-frequency`, `/config/radio-frequency/dashboard`.
    case dashboard

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "radio-frequency") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("radio-frequency", "dashboard")
        }
    }
}
