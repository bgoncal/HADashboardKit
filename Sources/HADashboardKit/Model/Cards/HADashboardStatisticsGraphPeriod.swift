import Foundation

/// What `period` of `StatisticsGraphCardConfig` can be.
public enum HADashboardStatisticsGraphPeriod: String, Equatable, Sendable, CaseIterable {
    case auto
    case fiveMinutes = "5minute"
    case hour
    case day
    case week
    case month
    /// A value this version of the package does not know.
    case unknown
}
