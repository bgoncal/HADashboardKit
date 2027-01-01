import Foundation

/// The repositories the list shows under one heading.
public struct MarketplaceListSection: Equatable, Sendable, Identifiable {
    public enum Kind: Hashable, Sendable {
        case status(MarketplaceRepositoryStatus)
        case type(MarketplaceRepositoryType)
        case source(MarketplaceSource)
        /// Everything, in a list that is not grouped.
        case all
    }

    public var kind: Kind
    public var repositories: [MarketplaceRepository]

    public var id: Kind { kind }

    public init(kind: Kind, repositories: [MarketplaceRepository]) {
        self.kind = kind
        self.repositories = repositories
    }
}
