import Foundation

/// A LoRaWAN network server the home is connected to (`LoRaWANConnection`): an entry of the
/// integration that talks to it.
public struct LoRaWANConnection: Equatable, Sendable, Identifiable {
    /// The config entry's id.
    public var id: String
    public var domain: String
    public var title: String
    /// The network server's own page, where devices are added.
    public var configurationURL: URL?

    public init(id: String, domain: String, title: String, configurationURL: URL? = nil) {
        self.id = id
        self.domain = domain
        self.title = title
        self.configurationURL = configurationURL
    }

    public init?(value: HADashboardValue?) {
        guard let value, let id = value["entry_id"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            domain: value["domain"]?.stringValue ?? "",
            title: value["title"]?.stringValue ?? "",
            configurationURL: value["configuration_url"]?.stringValue.flatMap { $0.isEmpty ? nil : URL(string: $0) }
        )
    }

    /// The integration's page, on this entry.
    public var entryAddress: String {
        "/config/integrations/integration/\(domain)#config_entry=\(id)"
    }
}
