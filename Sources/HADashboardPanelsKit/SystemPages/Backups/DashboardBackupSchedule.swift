import Foundation

/// The automatic backups' time of day, between the server's `HH:mm:ss` and what a page shows.
enum DashboardBackupSchedule {
    /// The time the server holds, written for a locale; `nil` when the system picks it.
    static func time(_ time: String?, locale: Locale) -> String? {
        // Written in the zone the time was set in, whatever zone the formatter would pick.
        var style = Date.FormatStyle(date: .omitted, time: .shortened).locale(locale)
        style.timeZone = Calendar.current.timeZone
        return date(time).map { $0.formatted(style) }
    }

    /// A date today at the server's time, for a time picker.
    static func date(_ time: String?) -> Date? {
        guard let parts = time?.split(separator: ":").compactMap({ Int($0) }), parts.count >= 2 else {
            return nil
        }
        return Calendar.current.date(bySettingHour: parts[0], minute: parts[1], second: 0, of: Date())
    }

    /// A picked time as the server holds it (`HH:mm:00`).
    static func time(of date: Date) -> String {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        return String(format: "%02d:%02d:00", parts.hour ?? 0, parts.minute ?? 0)
    }

    /// `DEFAULT_OPTIMIZED_BACKUP_START_TIME`…`END_TIME` (`data/backup.ts`): between when the
    /// system backs up when left to pick.
    static func optimalRange(locale: Locale) -> (start: String, end: String) {
        (time("04:45:00", locale: locale) ?? "4:45", time("05:45:00", locale: locale) ?? "5:45")
    }
}
