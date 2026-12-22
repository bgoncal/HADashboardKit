import Foundation

/// Where a dashboard of the settings' list comes from (`type` of the frontend's table).
public enum ManagedDashboardKind: String, CaseIterable, Sendable {
    /// One of the panels the server generates.
    case builtIn = "built_in"
    case userCreated = "user_created"
}
