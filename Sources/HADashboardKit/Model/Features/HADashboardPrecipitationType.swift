import Foundation

/// What a `precipitation-forecast` feature draws: how much, or how likely.
public enum HADashboardPrecipitationType: String, Equatable, Sendable, CaseIterable {
    case amount
    case probability
    /// A value this version of the package does not know.
    case unknown
}
