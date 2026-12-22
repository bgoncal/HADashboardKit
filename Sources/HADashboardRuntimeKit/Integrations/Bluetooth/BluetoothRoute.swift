import Foundation

/// The pages of the Bluetooth panel, by their address under `/config/bluetooth`
/// (`bluetooth-config-dashboard-router`), with the query each page reads.
public enum BluetoothRoute: IntegrationPanelRoute {
    /// `/config/bluetooth`, `/config/bluetooth/dashboard`.
    case dashboard
    /// `/config/bluetooth/adapter-info`: the adapters and proxies.
    case adapterInfo
    /// `/config/bluetooth/advertisement-monitor`, searched for an address when the link gives one
    /// (`?address=`).
    case advertisementMonitor(address: String?)
    /// `/config/bluetooth/connection-monitor`, searched for a scanner when the link gives one
    /// (`?source=`, as the adapters' rows do).
    case connectionMonitor(source: String?)
    /// `/config/bluetooth/visualization`: the network's map.
    case visualization

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "bluetooth") else {
            return nil
        }
        switch parts {
        case [], ["dashboard"]: self = .dashboard
        case ["adapter-info"]: self = .adapterInfo
        case ["advertisement-monitor"]: self = .advertisementMonitor(address: Self.value(address.query["address"]))
        case ["connection-monitor"]: self = .connectionMonitor(source: Self.value(address.query["source"]))
        case ["visualization"]: self = .visualization
        default: return nil
        }
    }

    public var address: String {
        switch self {
        case .dashboard:
            IntegrationAddress.config("bluetooth", "dashboard")
        case .adapterInfo:
            IntegrationAddress.config("bluetooth", "adapter-info")
        case let .advertisementMonitor(address):
            IntegrationAddress.config("bluetooth", "advertisement-monitor", query: ["address": address])
        case let .connectionMonitor(source):
            IntegrationAddress.config("bluetooth", "connection-monitor", query: ["source": source])
        case .visualization:
            IntegrationAddress.config("bluetooth", "visualization")
        }
    }

    private static func value(_ text: String?) -> String? {
        text.flatMap { $0.isEmpty ? nil : $0 }
    }
}
