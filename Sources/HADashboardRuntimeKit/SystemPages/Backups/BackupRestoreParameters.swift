import Foundation

/// What is restored from a backup (`RestoreBackupParams` of `backup/restore`): the backup, the
/// location it is read from, its password when it is encrypted, and which of its parts.
public struct BackupRestoreParameters: Equatable, Sendable {
    public var backupId: String
    public var agentId: String
    public var password: String?
    public var restoreAddons: [String]?
    public var restoreDatabase: Bool?
    public var restoreFolders: [String]?
    public var restoreHomeAssistant: Bool?

    public init(
        backupId: String,
        agentId: String,
        password: String? = nil,
        restoreAddons: [String]? = nil,
        restoreDatabase: Bool? = nil,
        restoreFolders: [String]? = nil,
        restoreHomeAssistant: Bool? = nil
    ) {
        self.backupId = backupId
        self.agentId = agentId
        self.password = password
        self.restoreAddons = restoreAddons
        self.restoreDatabase = restoreDatabase
        self.restoreFolders = restoreFolders
        self.restoreHomeAssistant = restoreHomeAssistant
    }

    /// The fields `backup/restore` is sent with: only what is set.
    public var value: HADashboardValue {
        var fields: [String: HADashboardValue] = ["backup_id": .string(backupId), "agent_id": .string(agentId)]
        if let password {
            fields["password"] = .string(password)
        }
        if let restoreAddons {
            fields["restore_addons"] = HADashboardValue(restoreAddons)
        }
        if let restoreDatabase {
            fields["restore_database"] = .bool(restoreDatabase)
        }
        if let restoreFolders {
            fields["restore_folders"] = HADashboardValue(restoreFolders)
        }
        if let restoreHomeAssistant {
            fields["restore_homeassistant"] = .bool(restoreHomeAssistant)
        }
        return .object(fields)
    }
}
