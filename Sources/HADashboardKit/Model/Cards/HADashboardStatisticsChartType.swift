import Foundation

/// What `chart_type` of `StatisticsGraphCardConfig` can be.
public enum HADashboardStatisticsChartType: String, Equatable, Sendable, CaseIterable {
    case line
    case bar
    case lineStack = "line-stack"
    case barStack = "bar-stack"
    /// A value this version of the package does not know.
    case unknown
}
