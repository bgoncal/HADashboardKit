import Foundation

/// The groups a user is in, which decide what they may do (`group_ids`).
public enum ConfigUserGroup: String, CaseIterable, Sendable {
    case admin = "system-admin"
    case users = "system-users"
    case readOnly = "system-read-only"
    /// One the server added after this was written.
    case unknown

    public init(value: String) {
        self = Self(rawValue: value) ?? .unknown
    }
}
