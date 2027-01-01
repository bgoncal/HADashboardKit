import Foundation

/// A few repositories to start with, on the Discover tab (`ha-marketplace-discover.ts`).
public enum MarketplaceDiscoverSection: String, CaseIterable, Identifiable, Sendable {
    /// The most starred ones.
    case popular
    /// The ones that changed last.
    case updated

    /// Enough to get an idea; the rest is on the Browse tab.
    private static let limit = 6

    public var id: String { rawValue }

    public func repositories(of repositories: [MarketplaceRepository]) -> [MarketplaceRepository] {
        let ordered = repositories.enumerated().sorted { left, right in
            switch self {
            case .popular where left.element.stars != right.element.stars:
                left.element.stars > right.element.stars
            case .updated where left.element.lastUpdated != right.element.lastUpdated:
                left.element.lastUpdated ?? .distantPast > right.element.lastUpdated ?? .distantPast
            case .popular, .updated:
                left.offset < right.offset
            }
        }
        return ordered.prefix(Self.limit).map(\.element)
    }

    /// Browsing everything the way the section picked from it.
    public var browseLink: MarketplaceBrowseLink {
        switch self {
        case .popular: MarketplaceBrowseLink(sort: MarketplaceSort(.stars, isDescending: true))
        case .updated: MarketplaceBrowseLink(sort: MarketplaceSort(.lastUpdated, isDescending: true))
        }
    }
}
