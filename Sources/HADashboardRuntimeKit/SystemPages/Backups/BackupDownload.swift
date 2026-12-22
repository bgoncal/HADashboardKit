import Foundation

/// Downloading a backup as the frontend does (`helper/download_backup.ts`): where it is fetched
/// from, and what has to be settled first when it is encrypted.
public enum BackupDownload {
    /// What to do before the file is fetched.
    public enum Step: Equatable, Sendable {
        /// Fetch it as it is: it is not encrypted there.
        case download
        /// Ask the server whether the stored key decrypts it, then fetch it decrypted.
        case checkStoredKey(String)
        /// Ask the user for the key it was encrypted with.
        case askForKey
    }

    /// What the server answers a key it was asked to check with.
    public enum CheckFailure: String, CaseIterable, Sendable {
        case passwordIncorrect = "password_incorrect"
        case decryptNotSupported = "decrypt_not_supported"
        /// Anything else: the download is given up, with the server's words.
        case unknown

        public init(code: String?) {
            self = code.flatMap(CheckFailure.init(rawValue:)) ?? .unknown
        }
    }

    /// The agent a backup is fetched from when none is named
    /// (`getPreferredAgentForDownload`), and the first step.
    public static func start(
        _ backup: BackupContent,
        agentId: String?,
        storedKey: String?
    ) -> (agentId: String, step: Step)? {
        guard let agent = agentId ?? BackupAgent.preferredForDownload(backup.agents.map(\.id)) else {
            return nil
        }
        guard backup.agents.first(where: { $0.id == agent })?.isProtected == true else {
            return (agent, .download)
        }
        guard let storedKey, !storedKey.isEmpty else {
            return (agent, .askForKey)
        }
        return (agent, .checkStoredKey(storedKey))
    }

    /// `getBackupDownloadUrl`: the path the file is served at, to be signed before it is opened.
    public static func path(backupId: String, agentId: String, password: String?) -> String {
        let key = password.flatMap { $0.isEmpty ? nil : "&password=\($0)" } ?? ""
        return "/api/backup/download/\(backupId)?agent_id=\(agentId)\(key)"
    }
}
