import Foundation

/// What `date_size` of `DateCardConfig` can be.
public enum HADashboardDateCardDateSize: String, Equatable, Sendable, CaseIterable {
    case small
    case medium
    case large
    /// A value this version of the package does not know.
    case unknown
}
