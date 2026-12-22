import Foundation

/// How many credentials a lock's user has to present (`MatterLockCredentialRule`).
public enum MatterLockCredentialRule: String, CaseIterable, Sendable {
    case single
    case dual
    case tri
    /// What the server says when it does not know, and what any other word is read as.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
