import Foundation

/// The page of the Modbus panel: `/config/modbus`.
public enum ModbusRoute: IntegrationPanelRoute {
    /// `/config/modbus` (`/config/modbus/dashboard` is read as the same page).
    case dashboard

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "modbus") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard: IntegrationAddress.config("modbus")
        }
    }
}
