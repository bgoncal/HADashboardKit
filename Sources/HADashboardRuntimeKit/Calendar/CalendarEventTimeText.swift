import Foundation

/// When an event is, in words: "All day", "09:00 – 10:00", or the days and times of one that spans
/// several, as the calendar page and the calendar card write it under its title.
public enum CalendarEventTimeText {
    public static func text(
        of event: CalendarEvent,
        calendar: Calendar,
        locale: Locale,
        allDay: String
    ) -> String {
        var time = Date.FormatStyle(date: .omitted, time: .shortened, locale: locale, calendar: calendar)
        time.timeZone = calendar.timeZone
        var dateTime = Date.FormatStyle(date: .abbreviated, time: .shortened, locale: locale, calendar: calendar)
        dateTime.timeZone = calendar.timeZone
        if event.isAllDay {
            let lastDay = calendar.date(byAdding: .day, value: -1, to: event.end) ?? event.end
            guard !calendar.isDate(event.start, inSameDayAs: lastDay), lastDay > event.start else {
                return allDay
            }
            var date = Date.FormatStyle(date: .abbreviated, time: .omitted, locale: locale, calendar: calendar)
            date.timeZone = calendar.timeZone
            return "\(event.start.formatted(date)) – \(lastDay.formatted(date))"
        }
        if calendar.isDate(event.start, inSameDayAs: event.end) {
            return "\(event.start.formatted(time)) – \(event.end.formatted(time))"
        }
        return "\(event.start.formatted(dateTime)) – \(event.end.formatted(dateTime))"
    }
}
