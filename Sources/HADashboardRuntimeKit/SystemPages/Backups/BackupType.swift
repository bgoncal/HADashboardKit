import Foundation

/// How a backup came to be (`computeBackupType` of `data/backup.ts`): made by the automatic
/// backups, by hand, or by the Supervisor before it updated an app.
public enum BackupType: String, CaseIterable, Sendable {
    case automatic
    case manual
    case appUpdate = "app_update"
    /// A type this version does not know, as a link's filter may name one.
    case unknown
}
