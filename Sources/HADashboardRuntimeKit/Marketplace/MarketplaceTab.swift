import Foundation

/// A tab of the Marketplace's dashboard, by the page of the frontend it is.
public enum MarketplaceTab: String, CaseIterable, Sendable {
    case discover
    case browse
    case installed

    public var iconName: String {
        switch self {
        case .discover: "mdi:compass-outline"
        case .browse: "mdi:view-grid-outline"
        case .installed: "mdi:check-circle-outline"
        }
    }

    /// The statuses a repository of the tab can have, in the order they are listed in
    /// (`statusesOfTab`).
    public var statuses: [MarketplaceRepositoryStatus] {
        MarketplaceRepositoryStatus.allCases.filter { status in
            self == .installed ? status.isInstalled : status != .unknown
        }
    }

    /// What the tab lists: the installed one what is installed, the others everything.
    public func repositories(of repositories: [MarketplaceRepository]) -> [MarketplaceRepository] {
        self == .installed ? repositories.filter(\.isInstalled) : repositories
    }
}
