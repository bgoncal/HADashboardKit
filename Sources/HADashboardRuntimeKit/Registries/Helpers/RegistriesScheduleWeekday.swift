import Foundation

/// A day of a schedule's week, as the server names it and in the frontend's `WEEKDAYS_LONG` order.
public enum RegistriesScheduleWeekday: String, CaseIterable, Identifiable, Sendable {
    case sunday
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday

    public var id: String {
        rawValue
    }

    /// The day's place in a week that starts on Sunday, as `Calendar`'s weekday symbols are listed.
    public var index: Int {
        Self.allCases.firstIndex(of: self) ?? 0
    }

    /// The days in the user's order (`localeWeekdays`), from the first day of their week as
    /// `Calendar.firstWeekday` numbers it: 1 for Sunday.
    public static func ordered(firstWeekday: Int) -> [RegistriesScheduleWeekday] {
        let start = ((firstWeekday - 1) % allCases.count + allCases.count) % allCases.count
        return Array(allCases[start...] + allCases[..<start])
    }
}
