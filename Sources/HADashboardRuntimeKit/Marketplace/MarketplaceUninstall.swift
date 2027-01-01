import Foundation

/// Uninstalling several repositories at once (`_uninstallSelected` of
/// `ha-marketplace-dashboard.ts`).
public struct MarketplaceUninstall: Equatable, Sendable {
    /// Repositories that share an integration. Its config entries go once, then each repository.
    public struct Unit: Equatable, Sendable, Identifiable {
        public let id: String
        public let repositories: [MarketplaceRepository]
        /// The config entries that run on the files.
        public let entryIds: [String]
    }

    public let units: [Unit]
    /// How many of the repositories are set up.
    public let inUseCount: Int

    public var count: Int { units.map(\.repositories.count).reduce(0, +) }

    /// - Parameter entries: The config entries of the server.
    public init(_ repositories: [MarketplaceRepository], entries: [ConfigEntry]) {
        let entryIds = Dictionary(grouping: entries, by: \.domain).mapValues { $0.map(\.entryId) }
        var order: [String] = []
        var groups: [String: [MarketplaceRepository]] = [:]
        for repository in repositories {
            let key = repository.integrationDomain ?? repository.id
            if groups[key] == nil {
                order.append(key)
            }
            groups[key, default: []].append(repository)
        }
        units = order.map { key in
            let repositories = groups[key] ?? []
            let domain = repositories.first?.integrationDomain
            return Unit(id: key, repositories: repositories, entryIds: domain.flatMap { entryIds[$0] } ?? [])
        }
        inUseCount = units.filter { !$0.entryIds.isEmpty }.map(\.repositories.count).reduce(0, +)
    }

    /// The repository whose files are all that is left of an integration, once its last config entry
    /// is gone (`offer-marketplace-uninstall.ts`).
    ///
    /// - Parameter entries: The config entries that are left.
    public static func leftover(
        of domain: String,
        in repositories: [MarketplaceRepository],
        entries: [ConfigEntry]
    ) -> MarketplaceRepository? {
        guard !entries.contains(where: { $0.domain == domain }) else {
            return nil
        }
        return repositories.first { $0.isInstalled && $0.integrationDomain == domain }
    }
}
