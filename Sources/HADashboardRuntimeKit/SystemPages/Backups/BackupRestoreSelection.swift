import Foundation

/// What of a backup is chosen to be restored (`ha-backup-details-restore` with its
/// `ha-backup-data-picker`): Home Assistant's settings, with the history when the backup holds
/// it, and which of its apps and folders.
public struct BackupRestoreSelection: Equatable, Sendable {
    /// Home Assistant's settings ("config" in the picker); the backup's history comes with them.
    public var homeAssistant: Bool
    /// The slugs of the apps chosen.
    public var addons: Set<String>
    public var folders: Set<String>

    public init(homeAssistant: Bool = false, addons: Set<String> = [], folders: Set<String> = []) {
        self.homeAssistant = homeAssistant
        self.addons = addons
        self.folders = folders
    }

    /// `_isRestoreDisabled`: nothing is chosen.
    public var isEmpty: Bool {
        !homeAssistant && addons.isEmpty && folders.isEmpty
    }

    /// What `backup/restore` is sent with (`_doRestoreBackup` of `dialog-restore-backup`): the
    /// backup read from the agent a download would use, the history when the settings are chosen
    /// and the backup holds it, and apps and folders only on a server with a Supervisor.
    public func parameters(
        of backup: BackupContent,
        password: String?,
        hasSupervisor: Bool
    ) -> BackupRestoreParameters? {
        guard let agentId = BackupAgent.preferredForDownload(backup.agents.map(\.id)) else {
            return nil
        }
        return BackupRestoreParameters(
            backupId: backup.id,
            agentId: agentId,
            password: password,
            restoreAddons: hasSupervisor ? backup.addons.map(\.slug).filter(addons.contains) : nil,
            restoreDatabase: backup.databaseIncluded && homeAssistant,
            restoreFolders: hasSupervisor ? backup.folders.filter(folders.contains) : nil,
            restoreHomeAssistant: homeAssistant
        )
    }
}
