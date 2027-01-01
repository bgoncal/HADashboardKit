import Foundation

/// The repositories that were added from a link, as their own page lists them
/// (`ha-marketplace-custom-repositories.ts`).
public enum MarketplaceCustomRepositories {
    /// - Parameters:
    ///   - types: The types this server's Marketplace has; others are left out.
    ///   - typeName: What a type is called, which is searched too.
    public static func list(
        in repositories: [MarketplaceRepository],
        types: [MarketplaceRepositoryType],
        search: String = "",
        typeName: (MarketplaceRepositoryType) -> String = { _ in "" }
    ) -> [MarketplaceRepository] {
        let search = MarketplaceSearch(search)
        return repositories
            .filter { $0.isCustom && types.contains($0.type) }
            .filter { search.matches([$0.name, $0.fullName, typeName($0.type)]) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
