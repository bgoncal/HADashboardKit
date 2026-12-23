import Foundation

/// When a log entry was logged, as the logs write it (`formatSystemLogTime`): the time with seconds
/// for today, the date with it before.
struct DashboardLogTimeFormat {
    let locale: Locale
    let now: Date
    let timeZone: TimeZone

    func string(_ date: Date) -> String {
        var calendar = Calendar.current
        calendar.timeZone = timeZone
        let time = Date.FormatStyle(date: .omitted, time: .standard, locale: locale, timeZone: timeZone)
        if calendar.isDate(date, inSameDayAs: now) || date > now {
            return date.formatted(time)
        }
        return date.formatted(Date.FormatStyle(
            date: .abbreviated,
            time: .standard,
            locale: locale,
            timeZone: timeZone
        ))
    }
}
