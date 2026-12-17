import Foundation

/// What `ticks` of `ClockCardConfig` can be.
public enum HADashboardClockTicks: String, Equatable, Sendable, CaseIterable {
    case none
    case quarter
    case hour
    case minute
    /// A value this version of the package does not know.
    case unknown
}
