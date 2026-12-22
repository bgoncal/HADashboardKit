import Foundation

/// What the backup manager is doing when a restart is asked for (`BackupManagerState`), as its
/// events say (`manager_state` of `backup/subscribe_events`): a restart waits for anything but
/// idle to end.
public enum RestartBackupState: String, CaseIterable, Sendable {
    case idle
    case createBackup = "create_backup"
    case receiveBackup = "receive_backup"
    case restoreBackup = "restore_backup"
    case blocked
    case unknown

    /// The state an event of the backup manager tells; `nil` for an event that tells none (the
    /// progress of an upload to one location, which has an `agent_id`).
    public init?(event: HADashboardValue) {
        guard event["agent_id"] == nil, let state = event["manager_state"]?.stringValue else {
            return nil
        }
        self = RestartBackupState(rawValue: state) ?? .unknown
    }
}
