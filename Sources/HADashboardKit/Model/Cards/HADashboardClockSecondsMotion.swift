import Foundation

/// What `seconds_motion` of `ClockCardConfig` can be.
public enum HADashboardClockSecondsMotion: String, Equatable, Sendable, CaseIterable {
    case continuous
    case tick
    /// A value this version of the package does not know.
    case unknown
}
