import Foundation

/// The entities an assistant is given by the YAML configuration (`EntityDomainFilter`): domains
/// and entities to include and to exclude. While it holds anything, the assistant's entities are
/// managed there and cannot be changed from the pages.
public struct EntityDomainFilter: Equatable, Sendable {
    public var includeDomains: [String]
    public var includeEntities: [String]
    public var excludeDomains: [String]
    public var excludeEntities: [String]

    public init(
        includeDomains: [String] = [],
        includeEntities: [String] = [],
        excludeDomains: [String] = [],
        excludeEntities: [String] = []
    ) {
        self.includeDomains = includeDomains
        self.includeEntities = includeEntities
        self.excludeDomains = excludeDomains
        self.excludeEntities = excludeEntities
    }

    public init(value: HADashboardValue?) {
        func strings(_ key: String) -> [String] {
            (value?[key]?.arrayValue ?? []).compactMap(\.stringValue)
        }
        self.init(
            includeDomains: strings("include_domains"),
            includeEntities: strings("include_entities"),
            excludeDomains: strings("exclude_domains"),
            excludeEntities: strings("exclude_entities")
        )
    }

    /// `isEmptyEntityDomainFilter`.
    public var isEmpty: Bool {
        includeDomains.isEmpty && includeEntities.isEmpty && excludeDomains.isEmpty && excludeEntities.isEmpty
    }

    /// Whether an entity passes (`generateEntityDomainFilter`).
    public func matches(_ entityId: String) -> Bool {
        let domain = String(entityId.split(separator: ".").first ?? "")
        let hasInclude = !includeDomains.isEmpty || !includeEntities.isEmpty
        let hasExclude = !excludeDomains.isEmpty || !excludeEntities.isEmpty
        if !hasInclude, !hasExclude {
            return true
        }
        if hasInclude, !hasExclude {
            return includeEntities.contains(entityId) || includeDomains.contains(domain)
        }
        if !hasInclude, hasExclude {
            return !excludeEntities.contains(entityId) && !excludeDomains.contains(domain)
        }
        // Both: an included domain passes unless the entity is excluded, and the excluded domains
        // are then ignored.
        if !includeDomains.isEmpty {
            return includeDomains.contains(domain)
                ? !excludeEntities.contains(entityId)
                : includeEntities.contains(entityId)
        }
        if !excludeDomains.isEmpty {
            return excludeDomains.contains(domain)
                ? includeEntities.contains(entityId)
                : !excludeEntities.contains(entityId)
        }
        return includeEntities.contains(entityId)
    }
}
