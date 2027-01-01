import Foundation

/// A version of a repository on GitHub (`MarketplaceRelease`), the newest first in a list.
public struct MarketplaceRelease: Equatable, Sendable, Identifiable {
    public var tag: String
    public var name: String
    public var publishedAt: Date?
    public var isPreRelease: Bool

    public var id: String { tag }

    public init(tag: String, name: String = "", publishedAt: Date? = nil, isPreRelease: Bool = false) {
        self.tag = tag
        self.name = name
        self.publishedAt = publishedAt
        self.isPreRelease = isPreRelease
    }

    public init?(value: HADashboardValue) {
        guard let tag = MarketplaceRepository.text(value["tag"]) else {
            return nil
        }
        self.init(
            tag: tag,
            name: value["name"]?.stringValue ?? "",
            publishedAt: ServerDate.date(value["published_at"]),
            isPreRelease: value["prerelease"]?.boolValue ?? false
        )
    }

    /// The versions of an answer to `marketplace/repository/releases`, in GitHub's order.
    public static func list(from value: HADashboardValue) -> [MarketplaceRelease] {
        (value.arrayValue ?? []).compactMap(MarketplaceRelease.init(value:))
    }

    /// The name, when it says more than the tag does.
    public var title: String? {
        name.isEmpty || name == tag ? nil : name
    }
}
