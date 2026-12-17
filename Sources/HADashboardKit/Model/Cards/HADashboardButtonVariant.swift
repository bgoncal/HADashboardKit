import Foundation

/// What `variant` of `EmptyStateButtonConfig` can be.
public enum HADashboardButtonVariant: String, Equatable, Sendable, CaseIterable {
    case brand
    case neutral
    case success
    case warning
    case danger
    /// A value this version of the package does not know.
    case unknown
}
