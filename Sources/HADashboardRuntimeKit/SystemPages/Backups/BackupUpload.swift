import Foundation

/// A backup file to hand to the server (`uploadBackup`).
public struct BackupUpload: Equatable, Sendable {
    public static let contentType = "application/x-tar"

    /// Where the file is on this device. It is sent from there: a backup can be larger than memory.
    public var file: URL
    /// The locations it is stored in.
    public var agentIds: [String]

    public init(file: URL, agentIds: [String]) {
        self.file = file
        self.agentIds = agentIds
    }

    /// `isSupportedBackupFile`: a `.tar` archive.
    public static func isSupported(_ file: URL) -> Bool {
        file.pathExtension.lowercased() == "tar"
    }

    /// The path it is posted to, with the locations as its query.
    var path: String {
        var components = URLComponents()
        components.queryItems = agentIds.map { URLQueryItem(name: "agent_id", value: $0) }
        // `+` is a space to a server reading a query, and `URLComponents` leaves it as it is.
        let query = (components.percentEncodedQuery ?? "").replacingOccurrences(of: "+", with: "%2B")
        return "/api/backup/upload?\(query)"
    }
}
