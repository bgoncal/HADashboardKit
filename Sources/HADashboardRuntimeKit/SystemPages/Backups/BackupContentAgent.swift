import Foundation

/// A backup in one of the places it is kept (`BackupContentAgent`, as the details page lists
/// them): its size there, whether it is encrypted there, and whether keeping it there worked.
public struct BackupContentAgent: Equatable, Identifiable, Sendable {
    /// The agent's id.
    public var id: String
    public var size: Double
    public var isProtected: Bool
    /// `false` for an agent the backup failed to reach.
    public var succeeded: Bool

    public init(id: String, size: Double = 0, isProtected: Bool = false, succeeded: Bool = true) {
        self.id = id
        self.size = size
        self.isProtected = isProtected
        self.succeeded = succeeded
    }
}
