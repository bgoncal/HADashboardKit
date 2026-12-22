import Foundation

/// The pages of the Thread panel, by their address under `/config/thread`
/// (`thread-config-dashboard-router`). The panel reads the Thread integration's config entry from
/// the `config_entry` query, for the diagnostics it offers to download, and carries it to the
/// network information page and back.
public enum ThreadRoute: IntegrationPanelRoute {
    /// `/config/thread`, `/config/thread/dashboard`.
    case dashboard(configEntryId: String?)
    /// `/config/thread/network-info/<dataset id>`.
    case networkInfo(datasetId: String, configEntryId: String?)

    public init?(address: IntegrationAddress) {
        guard let parts = address.parts(underConfigPanel: "thread") else {
            return nil
        }
        let configEntryId = address.query["config_entry"].flatMap { $0.isEmpty ? nil : $0 }
        switch parts.count {
        case 0:
            self = .dashboard(configEntryId: configEntryId)
        case 1 where parts[0] == "dashboard":
            self = .dashboard(configEntryId: configEntryId)
        case 2 where parts[0] == "network-info" && !parts[1].isEmpty:
            self = .networkInfo(datasetId: parts[1], configEntryId: configEntryId)
        default:
            return nil
        }
    }

    public var address: String {
        switch self {
        case let .dashboard(configEntryId):
            IntegrationAddress.config("thread", "dashboard", query: ["config_entry": configEntryId])
        case let .networkInfo(datasetId, configEntryId):
            IntegrationAddress.config("thread", "network-info", datasetId, query: ["config_entry": configEntryId])
        }
    }
}
