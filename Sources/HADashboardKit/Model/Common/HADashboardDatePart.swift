import Foundation

/// One piece of a date written piece by piece: the frontend's `ClockCardDatePart`.
public enum HADashboardDatePart: String, Equatable, Sendable, CaseIterable {
    case weekdayShort = "weekday-short"
    case weekdayLong = "weekday-long"
    case dayNumeric = "day-numeric"
    case day2Digit = "day-2-digit"
    case monthShort = "month-short"
    case monthLong = "month-long"
    case monthNumeric = "month-numeric"
    case month2Digit = "month-2-digit"
    case year2Digit = "year-2-digit"
    case yearNumeric = "year-numeric"
    case separatorDash = "separator-dash"
    case separatorSlash = "separator-slash"
    case separatorDot = "separator-dot"
    case separatorComma = "separator-comma"
    case separatorNewLine = "separator-new-line"
    /// A value this version of the package does not know.
    case unknown
}
