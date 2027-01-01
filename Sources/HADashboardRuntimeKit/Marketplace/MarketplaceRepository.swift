import Foundation

/// A repository of the Marketplace as its list has it (`RepositoryBase`).
public struct MarketplaceRepository: Equatable, Sendable, Identifiable {
    public var id: String
    public var name: String
    /// Its owner and its name on GitHub, like `owner/name`.
    public var fullName: String
    public var type: MarketplaceRepositoryType
    public var status: MarketplaceRepositoryStatus
    public var summary: String
    /// The accounts it names, as it writes them (``authorNames``).
    public var authors: [String]
    /// The integration's domain.
    public var domain: String?
    public var availableVersion: String
    public var installedVersion: String
    public var isInstalled: Bool
    public var isNew: Bool
    /// Whether a newer version waits, one that was not skipped (``Swift/Array/applyingSkippedUpdates(_:)``).
    public var hasUpdate: Bool
    public var isUpdateSkipped: Bool
    /// Whether this Home Assistant can run the newest version.
    public var canInstall: Bool
    /// Whether it was added from a link and is not in the catalog.
    public var isCustom: Bool
    /// Whether the integration is set up from the user interface.
    public var hasConfigFlow: Bool
    /// The Home Assistant the newest version needs, if it says.
    public var requiredVersion: String?
    /// The integration's categories, like `energy` or `energy.solar`.
    public var integrationCategories: [String]
    /// How the integration connects, like `zigbee` or `cloud`. Not every one says.
    public var connectivity: [String]
    public var topics: [String]
    public var downloads: Int
    public var stars: Int
    public var lastUpdated: Date?
    public var fileName: String
    public var localPath: String

    public init(
        id: String,
        name: String,
        fullName: String,
        type: MarketplaceRepositoryType,
        status: MarketplaceRepositoryStatus = .available,
        summary: String = "",
        authors: [String] = [],
        domain: String? = nil,
        availableVersion: String = "",
        installedVersion: String = "",
        isInstalled: Bool = false,
        isNew: Bool = false,
        hasUpdate: Bool = false,
        isUpdateSkipped: Bool = false,
        canInstall: Bool = true,
        isCustom: Bool = false,
        hasConfigFlow: Bool = false,
        requiredVersion: String? = nil,
        integrationCategories: [String] = [],
        connectivity: [String] = [],
        topics: [String] = [],
        downloads: Int = 0,
        stars: Int = 0,
        lastUpdated: Date? = nil,
        fileName: String = "",
        localPath: String = ""
    ) {
        self.id = id
        self.name = name
        self.fullName = fullName
        self.type = type
        self.status = status
        self.summary = summary
        self.authors = authors
        self.domain = domain
        self.availableVersion = availableVersion
        self.installedVersion = installedVersion
        self.isInstalled = isInstalled
        self.isNew = isNew
        self.hasUpdate = hasUpdate
        self.isUpdateSkipped = isUpdateSkipped
        self.canInstall = canInstall
        self.isCustom = isCustom
        self.hasConfigFlow = hasConfigFlow
        self.requiredVersion = requiredVersion
        self.integrationCategories = integrationCategories
        self.connectivity = connectivity
        self.topics = topics
        self.downloads = downloads
        self.stars = stars
        self.lastUpdated = lastUpdated
        self.fileName = fileName
        self.localPath = localPath
    }

    /// `nil` for something without an id, which nothing could be asked about.
    public init?(value: HADashboardValue) {
        guard let id = Self.text(value["id"]) else {
            return nil
        }
        let fullName = value["full_name"]?.stringValue ?? ""
        self.init(
            id: id,
            name: Self.text(value["name"]) ?? fullName,
            fullName: fullName,
            type: MarketplaceRepositoryType(value["category"]?.stringValue),
            status: MarketplaceRepositoryStatus(value["status"]?.stringValue),
            summary: value["description"]?.stringValue ?? "",
            authors: Self.texts(value["authors"]),
            domain: Self.text(value["domain"]),
            availableVersion: value["available_version"]?.stringValue ?? "",
            installedVersion: value["installed_version"]?.stringValue ?? "",
            isInstalled: value["installed"]?.boolValue ?? false,
            isNew: value["new"]?.boolValue ?? false,
            hasUpdate: value["pending_upgrade"]?.boolValue ?? false,
            canInstall: value["can_install"]?.boolValue ?? true,
            isCustom: value["custom"]?.boolValue ?? false,
            hasConfigFlow: value["config_flow"]?.boolValue ?? false,
            requiredVersion: Self.text(value["homeassistant"]),
            integrationCategories: Self.texts(value["integration_categories"]),
            connectivity: Self.texts(value["connectivity"]),
            topics: Self.texts(value["topics"]),
            downloads: value["downloads"]?.intValue ?? 0,
            stars: value["stars"]?.intValue ?? 0,
            lastUpdated: Self.lastUpdated(value["last_updated"]),
            fileName: value["file_name"]?.stringValue ?? "",
            localPath: value["local_path"]?.stringValue ?? ""
        )
    }

    /// The repositories of an answer to `marketplace/repositories/list`.
    public static func list(from value: HADashboardValue) -> [MarketplaceRepository] {
        (value.arrayValue ?? []).compactMap(MarketplaceRepository.init(value:))
    }

    public var source: MarketplaceSource {
        isCustom ? .custom : .catalog
    }

    /// Its page on GitHub.
    public var gitHubAddress: String {
        "https://github.com/\(fullName)"
    }

    /// Its issues on GitHub.
    public var issuesAddress: String {
        gitHubAddress + "/issues"
    }

    /// The domain of an integration, whose config entries run on the repository's files. Only an
    /// integration has them, whatever the server says about the others.
    public var integrationDomain: String? {
        type == .integration ? domain : nil
    }

    /// The installed version, or the newest one while nothing is installed.
    public var currentVersion: String {
        installedVersion.isEmpty ? availableVersion : installedVersion
    }

    /// The repository of a name on GitHub, where upper and lower case are the same
    /// (`findRepository`).
    public static func named(
        _ fullName: String,
        in repositories: [MarketplaceRepository]
    ) -> MarketplaceRepository? {
        repositories.first { $0.fullName.lowercased() == fullName.lowercased() }
    }

    static func text(_ value: HADashboardValue?) -> String? {
        value?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
    }

    static func texts(_ value: HADashboardValue?) -> [String] {
        (value?.arrayValue ?? []).compactMap(\.stringValue)
    }

    /// A date as text, or a number of milliseconds, 0 for a repository that never was updated.
    private static func lastUpdated(_ value: HADashboardValue?) -> Date? {
        if let milliseconds = value?.doubleValue {
            return milliseconds == 0 ? nil : Date(timeIntervalSince1970: milliseconds / 1000)
        }
        return ServerDate.date(value)
    }
}
