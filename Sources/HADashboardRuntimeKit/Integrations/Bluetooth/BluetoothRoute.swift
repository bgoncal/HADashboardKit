import Foundation

/// The pages of the Bluetooth panel, by their address under `/config/bluetooth`.
public enum BluetoothRoute: IntegrationPanelRoute {
    /// `/config/bluetooth`, `/config/bluetooth/dashboard`.
    case dashboard

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "bluetooth") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("bluetooth", "dashboard")
        }
    }
}
