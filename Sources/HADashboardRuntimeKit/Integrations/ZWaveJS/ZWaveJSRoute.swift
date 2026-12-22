import Foundation

/// The pages of the Z-Wave panel, by their address under `/config/zwave_js`
/// (`zwave_js-config-router`). Every page but the picker is about one network, named by the
/// `config_entry` of the address' query: an address without one is the picker's, and the panel's
/// own address with one is the dashboard's, as the frontend's router decides.
public enum ZWaveJSRoute: IntegrationPanelRoute {
    /// `/config/zwave_js`, `/config/zwave_js/picker`: the networks to choose from.
    case picker
    /// `/config/zwave_js/dashboard?config_entry=`.
    case dashboard(configEntry: String)
    /// `/config/zwave_js/add?config_entry=`: the dashboard with the add-device flow open.
    case add(configEntry: String)
    /// `/config/zwave_js/node_config/<device>?config_entry=`.
    case nodeConfig(deviceId: String, configEntry: String)
    /// `/config/zwave_js/statistics?config_entry=`.
    case statistics(configEntry: String)
    /// `/config/zwave_js/logs?config_entry=`.
    case logs(configEntry: String)
    /// `/config/zwave_js/provisioned?config_entry=`.
    case provisioned(configEntry: String)
    /// `/config/zwave_js/network-info?config_entry=`.
    case networkInfo(configEntry: String)
    /// `/config/zwave_js/options?config_entry=`.
    case options(configEntry: String)
    /// `/config/zwave_js/visualization?config_entry=`.
    case visualization(configEntry: String)

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "zwave_js") else {
            return nil
        }
        let pages = [
            "picker", "dashboard", "add", "node_config", "statistics", "logs", "provisioned", "network-info",
            "options", "visualization",
        ]
        let page = parts.first ?? "picker"
        guard pages.contains(page), parts.count <= (page == "node_config" ? 2 : 1) else {
            return nil
        }
        guard let entry = address.query["config_entry"], !entry.isEmpty else {
            // "Make sure that we have a config entry in the URL before rendering other pages."
            self = .picker
            return
        }
        switch page {
        case "picker", "dashboard": self = .dashboard(configEntry: entry)
        case "add": self = .add(configEntry: entry)
        case "node_config":
            guard parts.count == 2 else {
                return nil
            }
            self = .nodeConfig(deviceId: parts[1], configEntry: entry)
        case "statistics": self = .statistics(configEntry: entry)
        case "logs": self = .logs(configEntry: entry)
        case "provisioned": self = .provisioned(configEntry: entry)
        case "network-info": self = .networkInfo(configEntry: entry)
        case "options": self = .options(configEntry: entry)
        case "visualization": self = .visualization(configEntry: entry)
        default: return nil
        }
    }

    /// The network the page is about; `nil` for the picker.
    public var configEntry: String? {
        switch self {
        case .picker: nil
        case let .dashboard(entry), let .add(entry), let .nodeConfig(_, entry), let .statistics(entry),
             let .logs(entry), let .provisioned(entry), let .networkInfo(entry), let .options(entry),
             let .visualization(entry):
            entry
        }
    }

    public var address: String {
        let query = ["config_entry": configEntry]
        return switch self {
        case .picker: IntegrationAddress.config("zwave_js", "picker")
        case .dashboard: IntegrationAddress.config("zwave_js", "dashboard", query: query)
        case .add: IntegrationAddress.config("zwave_js", "add", query: query)
        case let .nodeConfig(deviceId, _): IntegrationAddress.config("zwave_js", "node_config", deviceId, query: query)
        case .statistics: IntegrationAddress.config("zwave_js", "statistics", query: query)
        case .logs: IntegrationAddress.config("zwave_js", "logs", query: query)
        case .provisioned: IntegrationAddress.config("zwave_js", "provisioned", query: query)
        case .networkInfo: IntegrationAddress.config("zwave_js", "network-info", query: query)
        case .options: IntegrationAddress.config("zwave_js", "options", query: query)
        case .visualization: IntegrationAddress.config("zwave_js", "visualization", query: query)
        }
    }
}
