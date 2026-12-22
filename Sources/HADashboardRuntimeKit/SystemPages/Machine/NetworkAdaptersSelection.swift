import Foundation

/// Which network adapters the integrations use (`ha-network` over `NetworkConfig`): all the ones
/// Home Assistant detects, or the ones ticked by hand. The rules are the frontend's.
public struct NetworkAdaptersSelection: Equatable, Sendable {
    public var adapters: [NetworkAdapterChoice]
    /// The adapters ticked by hand, by name; empty when Home Assistant configures itself.
    public var configuredAdapters: [String]
    /// Whether the adapters are listed although none is ticked: right after "Autoconfigure" was
    /// unticked.
    public var isExpanded = false

    public init(adapters: [NetworkAdapterChoice] = [], configuredAdapters: [String] = []) {
        self.adapters = adapters
        self.configuredAdapters = configuredAdapters
    }

    /// The selection of a `network` answer.
    public init(value: HADashboardValue?) {
        self.init(
            adapters: (value?["adapters"]?.arrayValue ?? []).compactMap(NetworkAdapterChoice.init(value:)),
            configuredAdapters: value?["configured_adapters"]?.stringArrayValue ?? []
        )
    }

    /// Whether Home Assistant picks the adapters ("Autoconfigure" ticked).
    public var isAutoConfigured: Bool {
        configuredAdapters.isEmpty
    }

    /// Whether each adapter is listed with a tick of its own.
    public var listsAdapters: Bool {
        !configuredAdapters.isEmpty || isExpanded
    }

    /// The adapters Home Assistant detects, each with its addresses: what follows "Detected:".
    public var detected: String {
        adapters.filter(\.isAuto).map { "\($0.name) (\($0.addressList))" }.joined(separator: " ")
    }

    /// Ticks or unticks "Autoconfigure". Unticked, the adapters are listed and the default one is
    /// ticked; ticked, none is and the list folds away.
    public mutating func setAutoConfigured(_ isAutoConfigured: Bool) {
        if isAutoConfigured {
            isExpanded = false
            configuredAdapters = []
        } else {
            isExpanded = true
            if let adapter = adapters.first(where: \.isDefault) {
                configuredAdapters = [adapter.name]
            }
        }
    }

    public func isUsed(_ adapter: NetworkAdapterChoice) -> Bool {
        configuredAdapters.contains(adapter.name)
    }

    /// Ticks or unticks an adapter.
    public mutating func setUsed(_ isUsed: Bool, adapter name: String) {
        if isUsed {
            if !configuredAdapters.contains(name) {
                configuredAdapters.append(name)
            }
        } else {
            configuredAdapters.removeAll { $0 == name }
        }
    }

    /// Only the adapters the Supervisor manages, when it names any: the others are its own
    /// (`ha-config-network` on a server with a Supervisor).
    public func keeping(interfaces: Set<String>) -> NetworkAdaptersSelection {
        guard !interfaces.isEmpty else {
            return self
        }
        var kept = self
        kept.adapters = adapters.filter { interfaces.contains($0.name) }
        return kept
    }
}
