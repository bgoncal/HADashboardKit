import HADashboardUIKit
import SwiftUI

/// How a schedule's days and times are written for the user, as `src/data/schedule.ts` formats
/// them: in the locale's clock and week.
enum RegistriesScheduleWords {
    /// Whether the locale writes times with AM and PM: the frontend's `useAmPm`.
    static func usesTwelveHours(_ locale: Locale) -> Bool {
        (DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: locale) ?? "").contains("a")
    }

    /// A block's time for display (`formatScheduleTime`). Schedules have no time zone, so the time
    /// is shown as it is; on a 24-hour clock the end of the day stays `24:00`.
    static func time(_ time: String, locale: Locale) -> String {
        let minutes = RegistriesScheduleTime.minutes(time)
        guard usesTwelveHours(locale), minutes.rounded() == minutes else {
            return time
        }
        var style = Date.FormatStyle(date: .omitted, time: .shortened)
        style.locale = locale
        style.timeZone = TimeZone(identifier: "UTC") ?? .current
        return Date(timeIntervalSince1970: minutes * 60).formatted(style)
    }

    /// The days of the week in the locale's order: `localeWeekdays`.
    static func weekdays(_ locale: Locale) -> [RegistriesScheduleWeekday] {
        RegistriesScheduleWeekday.ordered(firstWeekday: calendar(locale).firstWeekday)
    }

    /// What a day is called (`formatScheduleWeekday`), in full or short.
    static func name(of day: RegistriesScheduleWeekday, locale: Locale, isShort: Bool = false) -> String {
        let calendar = calendar(locale)
        let names = isShort ? calendar.shortStandaloneWeekdaySymbols : calendar.standaloneWeekdaySymbols
        return names.indices.contains(day.index) ? names[day.index] : day.rawValue
    }

    /// Days as a list with "and" (`formatListWithAnds`).
    static func list(_ days: [RegistriesScheduleWeekday], locale: Locale) -> String {
        let formatter = ListFormatter()
        formatter.locale = locale
        let names = days.map { name(of: $0, locale: locale) }
        return formatter.string(from: names) ?? names.joined(separator: ", ")
    }

    private static func calendar(_ locale: Locale) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        return calendar
    }
}
