import Foundation

/// A way integrations connect that the list can be narrowed down to.
public struct MarketplaceConnectivityOption: Equatable, Sendable, Identifiable {
    /// The connectivity, like `zigbee` or `cloud`.
    public var slug: String
    public var name: String

    public var id: String { slug }

    public init(slug: String, name: String) {
        self.slug = slug
        self.name = name
    }

    /// What repositories connect by, sorted by name (`_connectivityStates`). Ones this Home
    /// Assistant has no name for are left out.
    public static func options(
        in repositories: [MarketplaceRepository],
        words: MarketplaceListWords
    ) -> [MarketplaceConnectivityOption] {
        Set(repositories.flatMap(\.connectivity)).compactMap { slug in
            words.connectivity(slug).flatMap { name in
                name.isEmpty ? nil : MarketplaceConnectivityOption(slug: slug, name: name)
            }
        }.sorted { MarketplaceListArrangement.compare($0.name, $1.name) == .orderedAscending }
    }
}
