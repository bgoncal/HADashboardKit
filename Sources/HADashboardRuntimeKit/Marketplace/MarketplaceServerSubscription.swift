import Foundation

/// What the Marketplace's pages listen to on the server: `marketplace/subscribe` with a signal
/// (`subscribeMarketplaceChanges`, `subscribeMarketplaceInstallProgress`), and the integrations'
/// entries (`config_entries/subscribe`), which tell when the Marketplace itself is loaded.
public enum MarketplaceServerSubscription: CaseIterable, Sendable {
    case config
    case status
    case stage
    case repository
    case installProgress
    case configEntries

    /// The Marketplace's signal, `nil` for the entries, which are Home Assistant's own.
    public var signal: MarketplaceSignal? {
        switch self {
        case .config: .config
        case .status: .status
        case .stage: .stage
        case .repository: .repository
        case .installProgress: .installProgress
        case .configEntries: nil
        }
    }

    /// The WebSocket message that subscribes.
    public var webSocketMessage: HADashboardValue {
        guard let signal else { return ["type": "config_entries/subscribe"] }
        return ["type": "marketplace/subscribe", "signal": .string(signal.rawValue)]
    }

    /// What the panel reads again when it hears it, `nil` for the ones that carry their own.
    public var refreshed: MarketplaceServerRequest? {
        switch self {
        case .config, .status, .stage: .info
        case .repository: .repositories
        case .installProgress, .configEntries: nil
        }
    }

    /// The subscriptions the panel keeps while the Marketplace's entry is loaded.
    public static var changes: [MarketplaceServerSubscription] {
        allCases.filter { $0.refreshed != nil }
    }
}
