import Foundation

/// A stretch of time a period field offers by name, with the value it is written as: the
/// frontend's `PERIODS`.
public enum DashboardPeriodName: String, CaseIterable, Sendable {
    case none
    case today
    case yesterday
    case tomorrow
    case thisWeek = "this_week"
    case lastWeek = "last_week"
    case nextWeek = "next_week"
    case thisMonth = "this_month"
    case lastMonth = "last_month"
    case nextMonth = "next_month"
    case thisYear = "this_year"
    case lastYear = "last_year"
    case next7Days = "next_7d"
    case next30Days = "next_30d"
    case unknown

    /// `{calendar: {period: week, offset: -1}}`; `nil` for no period.
    public var value: HADashboardValue? {
        switch self {
        case .none, .unknown: nil
        case .today: Self.calendar("day", 0)
        case .yesterday: Self.calendar("day", -1)
        case .tomorrow: Self.calendar("day", 1)
        case .thisWeek: Self.calendar("week", 0)
        case .lastWeek: Self.calendar("week", -1)
        case .nextWeek: Self.calendar("week", 1)
        case .thisMonth: Self.calendar("month", 0)
        case .lastMonth: Self.calendar("month", -1)
        case .nextMonth: Self.calendar("month", 1)
        case .thisYear: Self.calendar("year", 0)
        case .lastYear: Self.calendar("year", -1)
        case .next7Days: Self.calendar("day", 7)
        case .next30Days: Self.calendar("day", 30)
        }
    }

    /// The name of a period as it is written; ``unknown`` for one that has none.
    public init(value: HADashboardValue?) {
        guard let value, !value.isNull else {
            self = .none
            return
        }
        guard let calendar = value["calendar"]?.objectValue, value.objectValue?.count == 1 else {
            self = .unknown
            return
        }
        let period = calendar["period"]?.stringValue ?? ""
        let written = Self.calendar(period, calendar["offset"]?.intValue ?? 0)
        self = Self.allCases.first { $0.value == written } ?? .unknown
    }

    private static func calendar(_ period: String, _ offset: Int) -> HADashboardValue {
        var calendar: [String: HADashboardValue] = ["period": .string(period)]
        if offset != 0 {
            calendar["offset"] = .number(Double(offset))
        }
        return ["calendar": .object(calendar)]
    }
}
