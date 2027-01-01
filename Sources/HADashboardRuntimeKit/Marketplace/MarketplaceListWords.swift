import Foundation

/// The translated words the list sorts, groups and labels its options by.
public struct MarketplaceListWords {
    public var type: (MarketplaceRepositoryType) -> String
    /// The name of an integration category or subcategory, `nil` for one this Home Assistant does
    /// not know, which is left out (`integrationCategoryName`).
    public var integrationCategory: (String) -> String?
    /// The name of a connectivity, like `zigbee`, `nil` for one this Home Assistant does not know,
    /// which is left out (`integrationConnectivityName`).
    public var connectivity: (String) -> String?

    public init(
        type: @escaping (MarketplaceRepositoryType) -> String,
        integrationCategory: @escaping (String) -> String?,
        connectivity: @escaping (String) -> String?
    ) {
        self.type = type
        self.integrationCategory = integrationCategory
        self.connectivity = connectivity
    }
}
