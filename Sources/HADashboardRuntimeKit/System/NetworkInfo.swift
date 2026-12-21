import Foundation

/// The server's network: its adapters and which it listens on (`network`), and the addresses it is
/// reached at (`network/url`).
public struct NetworkInfo: Equatable, Sendable {
    public var adapters: [NetworkAdapter]
    /// The adapters set to be used, by name; empty when they are picked automatically.
    public var configuredAdapters: [String]
    public var internalURL: String?
    public var externalURL: String?
    /// The address Home Assistant Cloud gives the server, when it has one.
    public var cloudURL: String?

    public init(
        adapters: [NetworkAdapter] = [],
        configuredAdapters: [String] = [],
        internalURL: String? = nil,
        externalURL: String? = nil,
        cloudURL: String? = nil
    ) {
        self.adapters = adapters
        self.configuredAdapters = configuredAdapters
        self.internalURL = internalURL
        self.externalURL = externalURL
        self.cloudURL = cloudURL
    }

    /// The network of a `network` answer and a `network/url` one.
    public init(network: HADashboardValue?, urls: HADashboardValue?) {
        self.init(
            adapters: (network?["adapters"]?.arrayValue ?? []).compactMap(NetworkAdapter.init(value:)),
            configuredAdapters: network?["configured_adapters"]?.stringArrayValue ?? [],
            internalURL: urls?["internal"]?.stringValue,
            externalURL: urls?["external"]?.stringValue,
            cloudURL: urls?["cloud"]?.stringValue
        )
    }

    /// Whether the adapters are picked automatically (`ha-config-network`'s "Autoconfigure").
    public var isAutoConfigured: Bool {
        configuredAdapters.isEmpty
    }

    /// Whether an adapter is used: picked by hand, or picked automatically by being enabled by
    /// default.
    public func isUsed(_ adapter: NetworkAdapter) -> Bool {
        isAutoConfigured ? adapter.isDefault : configuredAdapters.contains(adapter.name)
    }
}
