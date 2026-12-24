import Foundation

/// The automatic backups' settings (`BackupConfig` of `backup/config/info`): what a backup holds,
/// where it is kept, the key it is encrypted with, when it is made and how long it is kept.
public struct BackupSettings: Equatable, Sendable {
    public var automaticBackupsConfigured: Bool
    public var agentIds: [String]
    /// The apps included by slug; all of them when ``includeAllAddons``.
    public var includeAddons: [String]
    public var includeAllAddons: Bool
    public var includeDatabase: Bool
    public var includeFolders: [String]
    /// The encryption key. A secret: shown only when asked for.
    public var password: String?
    public var retention: BackupRetention
    public var recurrence: BackupScheduleRecurrence
    /// The time of day a backup is made at (`HH:mm:ss`); `nil` for the time the system picks.
    public var time: String?
    public var days: [BackupDay]
    /// Which agents keep their backups unencrypted, by agent id (`agents.<id>.protected == false`).
    public var unprotectedAgentIds: Set<String>
    /// How many backups an agent keeps, by agent id, for the agents that do not follow
    /// ``retention`` (`agents.<id>.retention`).
    public var agentRetention: [String: BackupRetention]
    public var nextAutomaticBackup: Date?

    public init(
        automaticBackupsConfigured: Bool = false,
        agentIds: [String] = [],
        includeAddons: [String] = [],
        includeAllAddons: Bool = false,
        includeDatabase: Bool = true,
        includeFolders: [String] = [],
        password: String? = nil,
        retention: BackupRetention = BackupRetention(),
        recurrence: BackupScheduleRecurrence = .never,
        time: String? = nil,
        days: [BackupDay] = [],
        unprotectedAgentIds: Set<String> = [],
        agentRetention: [String: BackupRetention] = [:],
        nextAutomaticBackup: Date? = nil
    ) {
        self.automaticBackupsConfigured = automaticBackupsConfigured
        self.agentIds = agentIds
        self.includeAddons = includeAddons
        self.includeAllAddons = includeAllAddons
        self.includeDatabase = includeDatabase
        self.includeFolders = includeFolders
        self.password = password
        self.retention = retention
        self.recurrence = recurrence
        self.time = time
        self.days = days
        self.unprotectedAgentIds = unprotectedAgentIds
        self.agentRetention = agentRetention
        self.nextAutomaticBackup = nextAutomaticBackup
    }

    /// The settings of a `backup/config/info` answer (under its `config`).
    public init(value: HADashboardValue) {
        let config = value["config"] ?? value
        let create = config["create_backup"]
        let schedule = config["schedule"]
        let agents = config["agents"]?.objectValue ?? [:]
        self.init(
            automaticBackupsConfigured: config["automatic_backups_configured"]?.boolValue ?? false,
            agentIds: create?["agent_ids"]?.stringArrayValue ?? [],
            includeAddons: create?["include_addons"]?.stringArrayValue ?? [],
            includeAllAddons: create?["include_all_addons"]?.boolValue ?? false,
            includeDatabase: create?["include_database"]?.boolValue ?? false,
            includeFolders: create?["include_folders"]?.stringArrayValue ?? [],
            password: create?["password"]?.stringValue,
            retention: BackupRetention(value: config["retention"]),
            recurrence: schedule?["recurrence"]?.stringValue
                .map { BackupScheduleRecurrence(rawValue: $0) ?? .unknown } ?? .never,
            time: schedule?["time"]?.stringValue,
            days: (schedule?["days"]?.stringArrayValue ?? []).map { BackupDay(rawValue: $0) ?? .unknown },
            unprotectedAgentIds: Set(agents.filter { $0.value["protected"]?.boolValue == false }.keys),
            agentRetention: agents.compactMapValues { agent in
                agent["retention"]?.objectValue.map { BackupRetention(value: .object($0)) }
            },
            nextAutomaticBackup: ServerDate.date(config["next_automatic_backup"])
        )
    }

    /// What saving the settings sends (`saveBackupConfig`): what a backup holds, the retention
    /// and the schedule, whole.
    public var update: BackupConfigUpdate {
        BackupConfigUpdate(value: .object([
            "create_backup": .object([
                "agent_ids": HADashboardValue(agentIds),
                "include_folders": HADashboardValue(includeFolders),
                "include_database": .bool(includeDatabase),
                "include_addons": HADashboardValue(includeAddons),
                "include_all_addons": .bool(includeAllAddons),
                "password": HADashboardValue(password),
            ]),
            "retention": retention.value,
            "schedule": .object([
                "recurrence": .string(recurrence.rawValue),
                "time": HADashboardValue(time),
                "days": HADashboardValue(days.map(\.rawValue)),
            ]),
        ]))
    }

    /// What turning an agent's encryption on or off sends: only that agent's `protected`
    /// (`ha-config-backup-location`).
    public static func protection(of agentId: String, isProtected: Bool) -> BackupConfigUpdate {
        BackupConfigUpdate(value: .object([
            "agents": .object([agentId: .object(["protected": .bool(isProtected)])]),
        ]))
    }

    /// What choosing how many backups an agent keeps sends: only that agent's `retention`, `null`
    /// for it to follow the settings of all of them (`ha-config-backup-location`).
    public static func retention(of agentId: String, _ retention: BackupRetention?) -> BackupConfigUpdate {
        BackupConfigUpdate(value: .object([
            "agents": .object([agentId: .object(["retention": retention?.value ?? .null])]),
        ]))
    }

    /// What a new encryption key sends: the key alone
    /// (`dialog-change-backup-encryption-key`, `dialog-set-backup-encryption-key`).
    public static func encryptionKey(_ key: String) -> BackupConfigUpdate {
        BackupConfigUpdate(value: .object(["create_backup": .object(["password": .string(key)])]))
    }

    /// The days a choice of recurrence leaves (`ha-backup-config-schedule`): every day unless
    /// the days are chosen one by one.
    public mutating func setRecurrence(_ new: BackupScheduleRecurrence) {
        recurrence = new
        if new != .customDays {
            days = []
        } else if days.isEmpty {
            days = BackupDay.allCases.filter { $0 != .unknown }
        }
    }

    /// Adds or removes a day, kept in the week's order.
    public mutating func toggle(_ day: BackupDay) {
        if days.contains(day) {
            days.removeAll { $0 == day }
        } else {
            days.append(day)
        }
        let order = BackupDay.allCases
        days.sort { (order.firstIndex(of: $0) ?? 0) < (order.firstIndex(of: $1) ?? 0) }
    }
}
