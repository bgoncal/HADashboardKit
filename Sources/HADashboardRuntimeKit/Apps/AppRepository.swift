import Foundation

/// A repository the store reads apps from (`StoreRepository`).
public struct AppRepository: Equatable, Sendable, Identifiable {
    public var slug: String
    public var name: String
    public var source: String?
    public var url: String?
    public var maintainer: String?

    public var id: String { slug }

    public init(slug: String, name: String, source: String? = nil, url: String? = nil, maintainer: String? = nil) {
        self.slug = slug
        self.name = name
        self.source = source
        self.url = url
        self.maintainer = maintainer
    }

    public init(value: HADashboardValue) {
        self.init(
            slug: value["slug"]?.stringValue ?? "",
            name: value["name"]?.stringValue ?? "",
            source: value["source"]?.stringValue,
            url: value["url"]?.stringValue,
            maintainer: value["maintainer"]?.stringValue
        )
    }
}
