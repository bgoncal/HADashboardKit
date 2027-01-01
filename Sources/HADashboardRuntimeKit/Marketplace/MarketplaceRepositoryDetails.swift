import Foundation

/// A repository with what only its page shows (`RepositoryInfo`).
public struct MarketplaceRepositoryDetails: Equatable, Sendable, Identifiable {
    public var repository: MarketplaceRepository
    /// Its README, of the installed version when there is one.
    public var readme: String
    /// Whether pre-releases count as updates.
    public var includesPreReleases: Bool
    public var defaultBranch: String
    /// The issues and pull requests that are open.
    public var openIssues: Int
    /// Whether it takes the place of an integration that comes with Home Assistant.
    public var replacesBuiltIn: Bool
    public var updateEntityId: String?
    public var versionKind: MarketplaceVersionKind

    public var id: String { repository.id }

    public init(
        repository: MarketplaceRepository,
        readme: String = "",
        includesPreReleases: Bool = false,
        defaultBranch: String = "main",
        openIssues: Int = 0,
        replacesBuiltIn: Bool = false,
        updateEntityId: String? = nil,
        versionKind: MarketplaceVersionKind = .version
    ) {
        self.repository = repository
        self.readme = readme
        self.includesPreReleases = includesPreReleases
        self.defaultBranch = defaultBranch
        self.openIssues = openIssues
        self.replacesBuiltIn = replacesBuiltIn
        self.updateEntityId = updateEntityId
        self.versionKind = versionKind
    }

    public init?(value: HADashboardValue) {
        guard let repository = MarketplaceRepository(value: value) else {
            return nil
        }
        self.init(
            repository: repository,
            readme: value["additional_info"]?.stringValue ?? "",
            includesPreReleases: value["beta"]?.boolValue ?? false,
            defaultBranch: value["default_branch"]?.stringValue ?? "",
            openIssues: value["issues"]?.intValue ?? 0,
            replacesBuiltIn: value["replaces_built_in"]?.boolValue ?? false,
            updateEntityId: MarketplaceRepository.text(value["update_entity_id"]),
            versionKind: MarketplaceVersionKind(value["version_or_commit"]?.stringValue)
        )
    }

    /// The version whose files its README's relative addresses point at (`repositoryUrl`).
    public var readmeReference: String {
        if repository.isInstalled, !repository.installedVersion.isEmpty {
            return repository.installedVersion
        }
        return repository.availableVersion.isEmpty ? defaultBranch : repository.availableVersion
    }
}
