import Foundation

/// A backup (`BackupContentExtended`): what it is called, when it was made, where it is kept,
/// what it holds and what went wrong while it was made.
public struct BackupContent: Equatable, Identifiable, Sendable {
    public var id: String
    public var name: String
    public var date: Date
    /// Where it is kept, the places it reached first, then those it failed to reach, each sorted
    /// as the frontend sorts agents (`computeAgents` of the details page).
    public var agents: [BackupContentAgent]
    public var failedAddons: [BackupAddon]
    public var failedFolders: [String]
    /// Whether the automatic backups made it. `false` for one made by hand.
    public var withAutomaticSettings: Bool
    /// Whether the Supervisor made it before it updated an app
    /// (`supervisor.addon_update` or `supervisor.app_update` in its metadata).
    public var isAppUpdate: Bool
    public var addons: [BackupAddon]
    public var databaseIncluded: Bool
    public var folders: [String]
    public var homeAssistantVersion: String?
    public var homeAssistantIncluded: Bool

    public init(
        id: String,
        name: String,
        date: Date,
        agents: [BackupContentAgent] = [],
        failedAddons: [BackupAddon] = [],
        failedFolders: [String] = [],
        withAutomaticSettings: Bool = false,
        isAppUpdate: Bool = false,
        addons: [BackupAddon] = [],
        databaseIncluded: Bool = false,
        folders: [String] = [],
        homeAssistantVersion: String? = nil,
        homeAssistantIncluded: Bool = true
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.agents = agents
        self.failedAddons = failedAddons
        self.failedFolders = failedFolders
        self.withAutomaticSettings = withAutomaticSettings
        self.isAppUpdate = isAppUpdate
        self.addons = addons
        self.databaseIncluded = databaseIncluded
        self.folders = folders
        self.homeAssistantVersion = homeAssistantVersion
        self.homeAssistantIncluded = homeAssistantIncluded
    }

    /// A backup of a `backup/info` or `backup/details` answer; `nil` without an id or a date.
    public init?(value: HADashboardValue) {
        guard let id = value["backup_id"]?.stringValue, let date = ServerDate.date(value["date"]) else {
            return nil
        }
        let failedIds = value["failed_agent_ids"]?.stringArrayValue ?? []
        let kept = value["agents"]?.objectValue ?? [:]
        let reached = kept.keys.filter { !failedIds.contains($0) }.sorted(by: BackupAgent.precedes)
        let agents = (reached + failedIds.sorted(by: BackupAgent.precedes)).map { agentId in
            BackupContentAgent(
                id: agentId,
                size: kept[agentId]?["size"]?.doubleValue ?? 0,
                isProtected: kept[agentId]?["protected"]?.boolValue ?? false,
                succeeded: !failedIds.contains(agentId)
            )
        }
        let metadata = value["extra_metadata"]?.objectValue ?? [:]
        self.init(
            id: id,
            name: value["name"]?.stringValue ?? id,
            date: date,
            agents: agents,
            failedAddons: (value["failed_addons"]?.arrayValue ?? []).compactMap(BackupAddon.init(value:)),
            failedFolders: value["failed_folders"]?.stringArrayValue ?? [],
            withAutomaticSettings: value["with_automatic_settings"]?.boolValue ?? false,
            isAppUpdate: ["supervisor.addon_update", "supervisor.app_update"].contains { key in
                metadata[key].map { !$0.isNull } ?? false
            },
            addons: (value["addons"]?.arrayValue ?? []).compactMap(BackupAddon.init(value:)),
            databaseIncluded: value["database_included"]?.boolValue ?? false,
            folders: value["folders"]?.stringArrayValue ?? [],
            homeAssistantVersion: value["homeassistant_version"]?.stringValue,
            homeAssistantIncluded: value["homeassistant_included"]?.boolValue ?? false
        )
    }

    /// `computeBackupSize`: the largest of its sizes across the places it is kept.
    public var size: Double {
        agents.map(\.size).max() ?? 0
    }

    /// `computeBackupType`: app-update backups only exist on a server with a Supervisor.
    public func type(hasSupervisor: Bool) -> BackupType {
        if withAutomaticSettings {
            return .automatic
        }
        return hasSupervisor && isAppUpdate ? .appUpdate : .manual
    }

    /// The ids of the places it failed to reach.
    public var failedAgentIds: [String] {
        agents.filter { !$0.succeeded }.map(\.id)
    }

    /// Whether anything went wrong while it was made, which the details say at their top.
    public var hasFailures: Bool {
        !failedAgentIds.isEmpty || !failedAddons.isEmpty || !failedFolders.isEmpty
    }
}
