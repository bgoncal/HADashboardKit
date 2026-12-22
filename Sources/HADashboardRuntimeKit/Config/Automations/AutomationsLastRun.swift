import Foundation

/// When an automation, a script or a scene last ran, as the frontend's lists say it
/// (`renderRelativeTimeColumn`): how long ago for the last few days, the date and the time for
/// anything older, with the year when it is not this one.
public enum AutomationsLastRun {
    /// How many whole days back the moment is still said as how long ago.
    static let relativeDays = 3

    /// - Parameter never: what to say of one that never ran.
    public static func text(
        _ date: Date?,
        now: Date = Date(),
        locale: Locale,
        timeZone: TimeZone = .current,
        never: String
    ) -> String {
        guard let date else {
            return never
        }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let days = Int(now.timeIntervalSince(date) / 86400)
        guard days > relativeDays else {
            let formatter = RelativeDateTimeFormatter()
            formatter.locale = locale
            formatter.dateTimeStyle = .named
            return formatter.localizedString(for: date, relativeTo: now)
        }
        var style = Date.FormatStyle(locale: locale, timeZone: timeZone).month(.abbreviated).day().hour().minute()
        if calendar.component(.year, from: date) != calendar.component(.year, from: now) {
            style = style.year()
        }
        return date.formatted(style)
    }
}
