import Foundation

/// What the system's pages, the developer tools and the discovery browsers read from the server
/// or ask it to do: one case per call, with its parameters. Each knows what it is on the wire, as
/// the frontend sends it (``call``): the WebSocket message or the REST call, whether it changes
/// the server, and whether it is destructive.
///
/// The cases are grouped as the pages are: backups, the core's settings and logs, the machine
/// (network, storage, hardware), the developer tools.
public enum SystemPagesServerRequest: Equatable, Sendable {
    // MARK: Backups (`src/data/backup.ts`)

    /// The backups, the manager's state and what the agents failed at (`backup/info`).
    case backupInfo
    /// One backup, with what its agents failed at (`backup/details`).
    case backupDetails(id: String)
    /// Where backups can be kept (`backup/agents/info`).
    case backupAgents
    /// The automatic backups' settings (`backup/config/info`).
    case backupConfig
    /// Changes the automatic backups' settings (`backup/config/update`): only what the update holds.
    case updateBackupConfig(BackupConfigUpdate)
    /// Makes a backup as the automatic ones are made (`backup/generate_with_automatic_settings`).
    case generateAutomaticBackup
    /// Makes a backup of what is chosen (`backup/generate`).
    case generateBackup(BackupGenerateParameters)
    /// Deletes a backup from every location (`backup/delete`).
    case deleteBackup(id: String)
    /// Restores a backup: the server restarts into what it held (`backup/restore`).
    case restoreBackup(BackupRestoreParameters)
    /// Whether a backup can be decrypted with a password while it is downloaded
    /// (`backup/can_decrypt_on_download`). It answers nothing, or fails.
    case canDecryptBackupOnDownload(id: String, agentId: String, password: String)
    /// Signs a path of the server so that it can be opened without the user's token for a short
    /// while (`auth/sign_path`), as the frontend does before a download.
    case signPath(String, expires: Int?)

    // MARK: Core settings and logs

    // MARK: Machine: network, storage, hardware

    // MARK: Developer tools and discovery

    /// What the request is on the wire.
    public var call: SystemPagesServerCall {
        switch self {
        // Backups
        case .backupInfo:
            .read("backup/info")
        case let .backupDetails(id):
            .read("backup/details", ["backup_id": .string(id)])
        case .backupAgents:
            .read("backup/agents/info")
        case .backupConfig:
            .read("backup/config/info")
        case let .updateBackupConfig(update):
            .write("backup/config/update", update.value)
        case .generateAutomaticBackup:
            .write("backup/generate_with_automatic_settings")
        case let .generateBackup(parameters):
            .write("backup/generate", parameters.value)
        case let .deleteBackup(id):
            .write("backup/delete", ["backup_id": .string(id)], isDestructive: true)
        case let .restoreBackup(parameters):
            .write("backup/restore", parameters.value, isDestructive: true)
        case let .canDecryptBackupOnDownload(id, agentId, password):
            .read(
                "backup/can_decrypt_on_download",
                ["backup_id": .string(id), "agent_id": .string(agentId), "password": .string(password)]
            )
        case let .signPath(path, expires):
            // Signing changes nothing a page shows, but it mints a credential: hosts treat it as a
            // write of its own.
            .write("auth/sign_path", expires.map { ["path": .string(path), "expires": .number(Double($0))] }
                ?? ["path": .string(path)])
        }
    }

    /// Whether the request creates, changes, deletes, restarts or reloads anything.
    public var changesServer: Bool {
        call.changesServer
    }

    /// Whether what it does cannot be taken back, or can lock the user out.
    public var isDestructive: Bool {
        call.isDestructive
    }
}
