import Foundation

/// Which figure of a statistic is shown: the frontend's `StatisticType`.
public enum HADashboardStatisticType: String, Equatable, Sendable, CaseIterable {
    case change
    case state
    case sum
    case min
    case max
    case mean
    /// A value this version of the package does not know.
    case unknown
}
