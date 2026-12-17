import Foundation

/// How a moment is written: the frontend's `TIMESTAMP_RENDERING_FORMATS`.
public enum HADashboardTimestampKind: String, Equatable, Sendable, CaseIterable {
    /// How long ago, or in how long: "5 minutes ago".
    case relative
    /// How long since, counted in full: "2 hours 5 minutes".
    case total
    case date
    case time
    case datetime
    case unknown
}
