import Foundation

/// Which clock a time is written on: the frontend's `TimeFormat`.
public enum HADashboardTimeFormat: String, Equatable, Sendable, CaseIterable {
    case language
    case system
    case twelveHours = "12"
    case twentyFourHours = "24"
    /// A value this version of the package does not know.
    case unknown
}
