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

    /// The repositories of an answer to `/store/repositories`.
    public static func list(from value: HADashboardValue) -> [AppRepository] {
        (value.arrayValue ?? []).map(AppRepository.init(value:))
    }

    /// The repositories that were added and so can be removed, by name whatever its case
    /// (`_filteredRepositories`).
    public static func added(in repositories: [AppRepository], locale: Locale = .current) -> [AppRepository] {
        repositories
            .filter { AppBuiltInRepository(slug: $0.slug) == .unknown }
            .sorted { $0.name.compare($1.name, options: [.caseInsensitive], locale: locale) == .orderedAscending }
    }

    /// Whether an installed app comes from the repository, which then cannot be removed
    /// (`_filteredUsedRepositories`).
    public func isUsed(by installed: [SupervisorApp]) -> Bool {
        installed.contains { $0.repository == slug }
    }
}
