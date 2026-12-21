import Foundation

/// Where a copy of a backup is kept: an agent (this system, Home Assistant Cloud, a network share),
/// with the copy's size and whether it is encrypted.
public struct BackupLocation: Identifiable, Equatable, Sendable {
    public var agentId: String
    /// In bytes.
    public var size: Double
    public var isProtected: Bool

    public var id: String {
        agentId
    }

    public init(agentId: String, size: Double, isProtected: Bool) {
        self.agentId = agentId
        self.size = size
        self.isProtected = isProtected
    }

    /// The agent that keeps backups on this system (`LOCAL_AGENT`), or on the Supervisor's disk
    /// (`HASSIO_LOCAL_AGENT`).
    public var isLocal: Bool {
        agentId == "backup.local" || agentId == "hassio.local"
    }

    /// The agent of Home Assistant Cloud (`CLOUD_AGENT`).
    public var isCloud: Bool {
        agentId == "cloud.cloud"
    }

    /// The integration that keeps the copy: what comes before the dot of its agent id.
    public var domain: String {
        String(agentId.split(separator: ".").first ?? Substring(agentId))
    }

    /// The order the frontend lists agents in (`compareAgents`): this system first, the cloud
    /// next, then the others by id.
    static func order(_ lhs: BackupLocation, _ rhs: BackupLocation) -> Bool {
        func rank(_ location: BackupLocation) -> Int {
            location.isLocal ? 0 : location.isCloud ? 1 : 2
        }
        if rank(lhs) != rank(rhs) {
            return rank(lhs) < rank(rhs)
        }
        return lhs.agentId < rhs.agentId
    }
}
