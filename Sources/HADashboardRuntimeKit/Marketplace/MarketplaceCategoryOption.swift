import Foundation

/// An integration category the list can be narrowed down to.
public struct MarketplaceCategoryOption: Equatable, Sendable, Identifiable {
    /// The category, like `energy`, or the subcategory, like `energy.solar`.
    public var slug: String
    public var name: String

    public var id: String { slug }

    public var isSubcategory: Bool { slug.contains(".") }

    public init(slug: String, name: String) {
        self.slug = slug
        self.name = name
    }

    /// The categories repositories are in, each subcategory after its category
    /// (`_integrationCategoryStates`). Ones this Home Assistant has no name for are left out.
    public static func options(
        in repositories: [MarketplaceRepository],
        words: MarketplaceListWords
    ) -> [MarketplaceCategoryOption] {
        let slugs = Set(repositories.flatMap(\.integrationCategories).flatMap { [category(of: $0), $0] })
        let named = slugs.compactMap { slug -> (option: MarketplaceCategoryOption, category: String)? in
            guard let name = words.integrationCategory(slug), !name.isEmpty,
                  let category = words.integrationCategory(category(of: slug)), !category.isEmpty else {
                return nil
            }
            return (MarketplaceCategoryOption(slug: slug, name: name), category)
        }
        return named.sorted { left, right in
            let categories = MarketplaceListArrangement.compare(left.category, right.category)
            if categories != .orderedSame {
                return categories == .orderedAscending
            }
            if left.option.isSubcategory != right.option.isSubcategory {
                return right.option.isSubcategory
            }
            return MarketplaceListArrangement.compare(left.option.name, right.option.name) == .orderedAscending
        }.map(\.option)
    }

    private static func category(of slug: String) -> String {
        slug.split(separator: ".").first.map(String.init) ?? slug
    }
}
