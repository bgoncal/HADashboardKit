import Foundation

/// The period a `statistic` card's figure is taken over: `period` of `StatisticCardConfig`.
public enum HADashboardStatisticCardPeriod: Equatable, Sendable {
    /// Between two moments, written as ISO 8601 text. Either may be left out.
    case fixed(start: String?, end: String?)
    case calendar(HADashboardCalendarPeriod)
    /// The last `duration`, ending `offset` ago.
    case rollingWindow(duration: HADashboardDuration?, offset: HADashboardDuration?)
    /// The period chosen on the energy dashboard: the old way of asking for it, which
    /// `energy_date_selection` replaced.
    case energyDateSelection
    /// A period this version of the package does not know.
    case unknown

    init?(value: HADashboardValue?) {
        guard let value else {
            return nil
        }
        if value.stringValue == "energy_date_selection" {
            self = .energyDateSelection
        } else if let fixed = value["fixed_period"] {
            self = .fixed(start: fixed["start"]?.stringValue, end: fixed["end"]?.stringValue)
        } else if let calendar = HADashboardCalendarPeriod(value: value["calendar"]) {
            self = .calendar(calendar)
        } else if let window = value["rolling_window"] {
            self = .rollingWindow(
                duration: HADashboardDuration(value: window["duration"]),
                offset: HADashboardDuration(value: window["offset"])
            )
        } else {
            self = .unknown
        }
    }
}
