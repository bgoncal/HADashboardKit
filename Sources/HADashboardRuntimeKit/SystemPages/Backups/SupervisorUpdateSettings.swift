import Foundation

/// What the Supervisor backs up before an update (`SupervisorUpdateConfig`).
public struct SupervisorUpdateSettings: Equatable, Sendable {
    /// Whether an app is backed up before its update.
    public var backsUpApps: Bool
    /// How many backups of an app are kept.
    public var appBackupCopies: Int
    /// Whether Home Assistant is backed up before its update.
    public var backsUpCore: Bool

    public init(backsUpApps: Bool = false, appBackupCopies: Int = 1, backsUpCore: Bool = false) {
        self.backsUpApps = backsUpApps
        self.appBackupCopies = appBackupCopies
        self.backsUpCore = backsUpCore
    }

    /// The settings of a `hassio/update/config/info` answer.
    public init(value: HADashboardValue) {
        self.init(
            backsUpApps: value["add_on_backup_before_update"]?.boolValue ?? false,
            appBackupCopies: value["add_on_backup_retain_copies"]?.intValue ?? 1,
            backsUpCore: value["core_backup_before_update"]?.boolValue ?? false
        )
    }

    /// The fields the settings are saved with, whole.
    public var value: HADashboardValue {
        [
            "add_on_backup_before_update": .bool(backsUpApps),
            "add_on_backup_retain_copies": .number(Double(appBackupCopies)),
            "core_backup_before_update": .bool(backsUpCore),
        ]
    }
}
