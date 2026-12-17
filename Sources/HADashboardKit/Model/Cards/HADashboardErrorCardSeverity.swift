import Foundation

/// What `severity` of `ErrorCardConfig` can be.
public enum HADashboardErrorCardSeverity: String, Equatable, Sendable, CaseIterable {
    case warning
    case error
    /// A value this version of the package does not know.
    case unknown
}
