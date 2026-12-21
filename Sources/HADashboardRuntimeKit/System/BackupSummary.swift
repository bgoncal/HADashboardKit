import Foundation

/// One backup, as `backup/info` lists it (`BackupContent`): what it holds and where it is kept.
public struct BackupSummary: Identifiable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var date: Date
    /// Where it is kept, by agent id (`backup.local`, `cloud.cloud`), with its size in bytes and
    /// whether it is encrypted there.
    public var locations: [BackupLocation]
    /// Whether it was made the way the automatic backups are.
    public var isAutomatic: Bool
    public var includesHomeAssistant: Bool
    public var includesDatabase: Bool
    public var homeAssistantVersion: String?
    /// The apps it holds, by name (or slug when nameless).
    public var apps: [String]
    public var folders: [String]
    /// The agents it could not be uploaded to.
    public var failedAgentIds: [String]

    public init(
        id: String,
        name: String,
        date: Date,
        locations: [BackupLocation] = [],
        isAutomatic: Bool = false,
        includesHomeAssistant: Bool = true,
        includesDatabase: Bool = true,
        homeAssistantVersion: String? = nil,
        apps: [String] = [],
        folders: [String] = [],
        failedAgentIds: [String] = []
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.locations = locations
        self.isAutomatic = isAutomatic
        self.includesHomeAssistant = includesHomeAssistant
        self.includesDatabase = includesDatabase
        self.homeAssistantVersion = homeAssistantVersion
        self.apps = apps
        self.folders = folders
        self.failedAgentIds = failedAgentIds
    }

    /// A backup of a `backup/info` answer; `nil` without an id or a date.
    public init?(value: HADashboardValue) {
        guard let id = value["backup_id"]?.stringValue,
              let date = value["date"]?.stringValue.flatMap(BackupsInfo.date(from:)) else {
            return nil
        }
        let locations = (value["agents"]?.objectValue ?? [:]).map { agentId, agent in
            BackupLocation(
                agentId: agentId,
                size: agent["size"]?.doubleValue ?? 0,
                isProtected: agent["protected"]?.boolValue ?? false
            )
        }
        self.init(
            id: id,
            name: value["name"]?.stringValue ?? id,
            date: date,
            locations: locations.sorted { BackupLocation.order($0, $1) },
            isAutomatic: value["with_automatic_settings"]?.boolValue ?? false,
            includesHomeAssistant: value["homeassistant_included"]?.boolValue ?? true,
            includesDatabase: value["database_included"]?.boolValue ?? true,
            homeAssistantVersion: value["homeassistant_version"]?.stringValue,
            apps: (value["addons"]?.arrayValue ?? []).compactMap { $0["name"]?.stringValue ?? $0["slug"]?.stringValue },
            folders: value["folders"]?.stringArrayValue ?? [],
            failedAgentIds: value["failed_agent_ids"]?.stringArrayValue ?? []
        )
    }

    /// Its size: the largest of its copies, as the backups list shows it.
    public var size: Double {
        locations.map(\.size).max() ?? 0
    }
}
