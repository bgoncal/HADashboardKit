import Foundation

/// The backups and how the automatic ones went, from `backup/info`.
public struct BackupsInfo: Equatable, Sendable {
    /// Newest first.
    public var backups: [BackupSummary]
    public var lastAttemptedAutomaticBackup: Date?
    public var lastCompletedAutomaticBackup: Date?
    public var nextAutomaticBackup: Date?
    /// What the backup manager is doing: `idle`, `create_backup`, `restore_backup`…
    public var state: String?

    public init(
        backups: [BackupSummary] = [],
        lastAttemptedAutomaticBackup: Date? = nil,
        lastCompletedAutomaticBackup: Date? = nil,
        nextAutomaticBackup: Date? = nil,
        state: String? = nil
    ) {
        self.backups = backups
        self.lastAttemptedAutomaticBackup = lastAttemptedAutomaticBackup
        self.lastCompletedAutomaticBackup = lastCompletedAutomaticBackup
        self.nextAutomaticBackup = nextAutomaticBackup
        self.state = state
    }

    /// The backups of a `backup/info` answer, newest first.
    public init(value: HADashboardValue) {
        self.init(
            backups: (value["backups"]?.arrayValue ?? []).compactMap(BackupSummary.init(value:))
                .sorted { $0.date > $1.date },
            lastAttemptedAutomaticBackup: value["last_attempted_automatic_backup"]?.stringValue
                .flatMap(Self.date(from:)),
            lastCompletedAutomaticBackup: value["last_completed_automatic_backup"]?.stringValue
                .flatMap(Self.date(from:)),
            nextAutomaticBackup: value["next_automatic_backup"]?.stringValue.flatMap(Self.date(from:)),
            state: value["state"]?.stringValue
        )
    }

    /// Whether the last automatic backup failed: it was attempted after the last one that
    /// completed.
    public var lastAutomaticBackupFailed: Bool {
        guard let attempted = lastAttemptedAutomaticBackup else {
            return false
        }
        guard let completed = lastCompletedAutomaticBackup else {
            return true
        }
        return attempted > completed
    }

    /// Whether a backup is being made.
    public var isCreatingBackup: Bool {
        state == "create_backup"
    }

    /// A date as the server writes one: ISO 8601, with or without fractions of a second.
    public static func date(from text: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: text) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: text)
    }
}
