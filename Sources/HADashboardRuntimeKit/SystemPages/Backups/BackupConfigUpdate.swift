import Foundation

/// A change to the automatic backups' settings (`BackupMutableConfig` of `backup/config/update`):
/// the fields it holds are sent as they are, the others are left as the server has them.
public struct BackupConfigUpdate: Equatable, Sendable {
    /// The update's fields, by the server's names (`create_backup`, `retention`, `schedule`,
    /// `agents`, `automatic_backups_configured`).
    public var value: HADashboardValue

    public init(value: HADashboardValue) {
        self.value = value
    }
}
