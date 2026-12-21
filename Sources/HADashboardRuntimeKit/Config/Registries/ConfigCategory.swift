import Foundation

/// A category of one page's items (`CategoryRegistryEntry` of `config/category_registry/list`).
public struct ConfigCategory: Identifiable, Equatable, Sendable {
    public var id: String {
        categoryId
    }

    public let categoryId: String
    public let name: String
    public let icon: String?

    public init(categoryId: String, name: String, icon: String? = nil) {
        self.categoryId = categoryId
        self.name = name
        self.icon = icon
    }

    public init?(value: HADashboardValue) {
        guard let categoryId = value["category_id"]?.stringValue else {
            return nil
        }
        self.init(
            categoryId: categoryId,
            name: value["name"]?.stringValue ?? categoryId,
            icon: value["icon"]?.stringValue
        )
    }

    /// Reads the reply to `config/category_registry/list`, sorted by name.
    public static func list(from value: HADashboardValue) -> [ConfigCategory] {
        (value.arrayValue ?? []).compactMap(ConfigCategory.init(value:))
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
