import Foundation

/// What the backups' pages read at once (`BackupInfo` of `backup/info`): the backups, newest
/// first, what the manager is doing, and how the automatic backups went.
public struct BackupOverview: Equatable, Sendable {
    public var backups: [BackupContent]
    public var state: BackupManagerState
    public var lastAttemptedAutomaticBackup: Date?
    public var lastCompletedAutomaticBackup: Date?
    public var nextAutomaticBackup: Date?
    /// What each agent said went wrong when it was last asked, by agent id.
    public var agentErrors: [String: String]

    public init(
        backups: [BackupContent] = [],
        state: BackupManagerState = .idle,
        lastAttemptedAutomaticBackup: Date? = nil,
        lastCompletedAutomaticBackup: Date? = nil,
        nextAutomaticBackup: Date? = nil,
        agentErrors: [String: String] = [:]
    ) {
        self.backups = backups
        self.state = state
        self.lastAttemptedAutomaticBackup = lastAttemptedAutomaticBackup
        self.lastCompletedAutomaticBackup = lastCompletedAutomaticBackup
        self.nextAutomaticBackup = nextAutomaticBackup
        self.agentErrors = agentErrors
    }

    public init(value: HADashboardValue) {
        self.init(
            backups: (value["backups"]?.arrayValue ?? []).compactMap(BackupContent.init(value:))
                .sorted { $0.date > $1.date },
            state: value["state"]?.stringValue.map { BackupManagerState(rawValue: $0) ?? .unknown } ?? .idle,
            lastAttemptedAutomaticBackup: ServerDate.date(value["last_attempted_automatic_backup"]),
            lastCompletedAutomaticBackup: ServerDate.date(value["last_completed_automatic_backup"]),
            nextAutomaticBackup: ServerDate.date(value["next_automatic_backup"]),
            agentErrors: (value["agent_errors"]?.objectValue ?? [:]).compactMapValues(\.stringValue)
        )
    }

    /// Whether the last automatic backup that was tried did not complete
    /// (`ha-backup-overview-summary`: attempted later than completed).
    public var lastAutomaticBackupFailed: Bool {
        guard let attempted = lastAttemptedAutomaticBackup else {
            return false
        }
        return lastCompletedAutomaticBackup.map { attempted > $0 } ?? true
    }

    /// The newest backup the automatic backups made.
    public var lastAutomaticBackup: BackupContent? {
        backups.first(where: \.withAutomaticSettings)
    }

    /// How many backups there are of a type, and how much room they take together, as the
    /// overview's "My backups" card says.
    public func summary(of type: BackupType, hasSupervisor: Bool) -> (count: Int, size: Double) {
        let ofType = backups.filter { $0.type(hasSupervisor: hasSupervisor) == type }
        return (ofType.count, ofType.reduce(0) { $0 + $1.size })
    }

    /// The backups a search and a choice of types leave: the search looks in the names, an empty
    /// choice of types keeps them all (`ha-config-backup-backups`).
    public func filtered(search: String, types: Set<BackupType>, hasSupervisor: Bool) -> [BackupContent] {
        let words = search.lowercased().split(separator: " ")
        return backups.filter { backup in
            (types.isEmpty || types.contains(backup.type(hasSupervisor: hasSupervisor)))
                && words.allSatisfy { backup.name.lowercased().contains($0) }
        }
    }
}
