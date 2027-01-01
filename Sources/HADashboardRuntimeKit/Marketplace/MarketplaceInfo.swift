import Foundation

/// What the server says about its Marketplace (`marketplace/info`).
public struct MarketplaceInfo: Equatable, Sendable {
    /// The types of repositories it handles.
    public var categories: [MarketplaceRepositoryType]
    /// Why nothing can be added, `nil` while everything works.
    public var disabledReason: MarketplaceDisabledReason?
    public var isGitHubConnected: Bool
    public var hasPendingTasks: Bool
    public var resourceMode: MarketplaceResourceMode
    public var stage: MarketplaceStage?
    public var isStartingUp: Bool
    public var version: String?
    /// Whether someone read and accepted what installing from the community means.
    public var isWarningAccepted: Bool

    public init(
        categories: [MarketplaceRepositoryType] = [.integration, .plugin, .template, .theme],
        disabledReason: MarketplaceDisabledReason? = nil,
        isGitHubConnected: Bool = false,
        hasPendingTasks: Bool = false,
        resourceMode: MarketplaceResourceMode = .storage,
        stage: MarketplaceStage? = .running,
        isStartingUp: Bool = false,
        version: String? = nil,
        isWarningAccepted: Bool = false
    ) {
        self.categories = categories
        self.disabledReason = disabledReason
        self.isGitHubConnected = isGitHubConnected
        self.hasPendingTasks = hasPendingTasks
        self.resourceMode = resourceMode
        self.stage = stage
        self.isStartingUp = isStartingUp
        self.version = version
        self.isWarningAccepted = isWarningAccepted
    }

    public init(value: HADashboardValue) {
        self.init(
            categories: MarketplaceRepositoryType.list(from: value["categories"]),
            // An empty reason is none, as in the frontend.
            disabledReason: value["disabled_reason"]?.stringValue
                .flatMap { $0.isEmpty ? nil : MarketplaceDisabledReason($0) },
            isGitHubConnected: value["github_connected"]?.boolValue ?? false,
            hasPendingTasks: value["has_pending_tasks"]?.boolValue ?? false,
            resourceMode: MarketplaceResourceMode(value["lovelace_mode"]?.stringValue),
            stage: value["stage"]?.stringValue.map { MarketplaceStage($0) },
            isStartingUp: value["startup"]?.boolValue ?? false,
            version: value["version"]?.stringValue,
            // Accepting it is asked for unless the server says it was.
            isWarningAccepted: value["warning_accepted"]?.boolValue ?? false
        )
    }
}
