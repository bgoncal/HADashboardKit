import Foundation

/// What the list is narrowed down to; an empty list shows everything (`RepositoryFilters`).
public struct MarketplaceFilters: Equatable, Sendable {
    public var statuses: [MarketplaceRepositoryStatus]
    public var types: [MarketplaceRepositoryType]
    public var sources: [MarketplaceSource]
    /// Categories like `energy`, which takes in its subcategories, or `energy.solar`.
    public var integrationCategories: [String]
    /// How an integration connects, like `zigbee` or `cloud`.
    public var connectivity: [String]

    public init(
        statuses: [MarketplaceRepositoryStatus] = [],
        types: [MarketplaceRepositoryType] = [],
        sources: [MarketplaceSource] = [],
        integrationCategories: [String] = [],
        connectivity: [String] = []
    ) {
        self.statuses = statuses
        self.types = types
        self.sources = sources
        self.integrationCategories = integrationCategories
        self.connectivity = connectivity
    }

    /// How many of the filters pick something, which the toolbar's button shows.
    public var count: Int {
        [
            statuses.isEmpty, types.isEmpty, sources.isEmpty, integrationCategories.isEmpty, connectivity.isEmpty,
        ].filter { !$0 }.count
    }

    public var isEmpty: Bool { count == 0 }

    /// Whether they show a repository (`matchesFilters`).
    public func matches(_ repository: MarketplaceRepository) -> Bool {
        // Installed takes in what waits for an update or a restart, it is installed too.
        let hasStatus = statuses.isEmpty || statuses.contains(repository.status)
            || statuses.contains(.installed) && repository.isInstalled
        let hasCategory = integrationCategories.isEmpty || integrationCategories.contains { slug in
            repository.integrationCategories.contains { $0 == slug || $0.hasPrefix(slug + ".") }
        }
        return hasStatus && hasCategory
            && (connectivity.isEmpty || connectivity.contains(where: repository.connectivity.contains))
            && (types.isEmpty || types.contains(repository.type))
            && (sources.isEmpty || sources.contains(repository.source))
    }

    /// The filters a tab can use, without a status, a category or a connectivity it has nothing of,
    /// which would leave it empty (`filtersOfTab`). The lists are `nil` until the repositories loaded.
    public func ofTab(
        _ tab: MarketplaceTab,
        integrationCategories listedCategories: [String]?,
        connectivity listedConnectivity: [String]?
    ) -> MarketplaceFilters {
        var result = self
        result.statuses = statuses.filter(tab.statuses.contains)
        if let listedCategories {
            result.integrationCategories = integrationCategories.filter(listedCategories.contains)
        }
        if let listedConnectivity {
            result.connectivity = connectivity.filter(listedConnectivity.contains)
        }
        return result
    }
}
