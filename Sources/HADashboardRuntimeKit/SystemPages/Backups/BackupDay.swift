import Foundation

/// A day of the week an automatic backup can be made on (`BackupDay`, in `BACKUP_DAYS`' order).
public enum BackupDay: String, CaseIterable, Sendable {
    case mon, tue, wed, thu, fri, sat, sun
    /// A day this version does not know.
    case unknown
}
