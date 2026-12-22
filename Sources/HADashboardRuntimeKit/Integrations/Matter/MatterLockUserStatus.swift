import Foundation

/// Whether a lock's user slot is taken and enabled (`MatterLockUserStatus`).
public enum MatterLockUserStatus: String, CaseIterable, Sendable {
    case available
    case occupiedEnabled = "occupied_enabled"
    case occupiedDisabled = "occupied_disabled"
    /// What the server says when it does not know, and what any other word is read as.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
