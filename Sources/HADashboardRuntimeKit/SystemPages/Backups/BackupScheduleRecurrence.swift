import Foundation

/// How often automatic backups are made (`BackupScheduleRecurrence`).
public enum BackupScheduleRecurrence: String, CaseIterable, Sendable {
    case never
    case daily
    case customDays = "custom_days"
    /// A recurrence this version does not know.
    case unknown
}
