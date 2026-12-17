import Foundation

/// How fine a forecast feature's forecast is: the frontend's `ForecastResolution`.
public enum HADashboardForecastResolution: String, Equatable, Sendable, CaseIterable {
    case daily
    case twiceDaily = "twice_daily"
    case hourly
    /// A value this version of the package does not know.
    case unknown
}
