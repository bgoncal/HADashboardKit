import Foundation

/// What the backup manager is doing (`BackupManagerState` of `data/backup_manager.ts`).
public enum BackupManagerState: String, CaseIterable, Sendable {
    case idle
    case createBackup = "create_backup"
    case blocked
    case receiveBackup = "receive_backup"
    case restoreBackup = "restore_backup"
    /// A state this version does not know.
    case unknown
}
