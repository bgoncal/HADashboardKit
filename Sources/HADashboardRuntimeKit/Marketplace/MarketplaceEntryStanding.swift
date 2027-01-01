import Foundation

/// Where the Marketplace's own config entry is, from the messages of `config_entries/subscribe`
/// (`_handleConfigEntryUpdates` in `ha-panel-marketplace`).
public struct MarketplaceEntryStanding: Equatable, Sendable {
    public static let domain = "marketplace"

    public private(set) var entry: ConfigEntry?
    public private(set) var isRemoved = false

    public init(entry: ConfigEntry? = nil) {
        self.entry = entry
    }

    /// Whether the Marketplace answers: it does a moment after Home Assistant started, and again
    /// after every reload of its entry.
    public var isLoaded: Bool {
        entry?.state == .loaded
    }

    /// It could not start yet and Home Assistant tries again by itself.
    public var isRetrying: Bool {
        entry?.state == .setupRetry
    }

    public var problem: MarketplaceEntryProblem? {
        if isRemoved { return .removed }
        guard let entry else { return nil }
        if entry.isDisabled { return .disabled }
        switch entry.state {
        case .setupError, .migrationError, .failedUnload:
            return .failed(reason: entry.reason.flatMap { $0.isEmpty ? nil : $0 })
        case .loaded, .setupRetry, .notLoaded, .setupInProgress, .unloadInProgress, .unknown:
            return nil
        }
    }

    /// Takes in a message, and tells whether what the pages show has to be read (again): the
    /// entry became loaded, or it is loaded and the subscription started over, as it does when
    /// the connection comes back.
    public mutating func apply(_ message: HADashboardValue) -> Bool {
        for update in message.arrayValue ?? [] {
            guard let entry = update["entry"].flatMap(ConfigEntry.init(value:)), entry.domain == Self.domain else {
                continue
            }
            let wasLoaded = isLoaded
            let change = MarketplaceEntryChange(update["type"]?.stringValue)
            isRemoved = change == .removed
            self.entry = isRemoved ? nil : entry
            return isLoaded && (!wasLoaded || change == .current)
        }
        return false
    }
}
