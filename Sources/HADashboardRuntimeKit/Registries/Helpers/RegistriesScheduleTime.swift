import Foundation

/// The times of a schedule's blocks, as the frontend's `src/data/schedule.ts` reads and writes
/// them: `HH:MM`, with the seconds the API may have added, and `24:00` for the end of the day.
public enum RegistriesScheduleTime {
    public static let minutesPerDay = 1440.0
    /// `schedule.get_schedule` writes the end of the day as Python's `time.max`.
    static let endOfDay = "23:59:59.999999"

    /// `HH:MM` or `HH:MM:SS` in minutes since midnight, the seconds as a fraction: `timeToMinutes`.
    public static func minutes(_ time: String) -> Double {
        let parts = time.split(separator: ":", omittingEmptySubsequences: false).map { Double($0) ?? 0 }
        let hours = parts.first ?? 0
        let minutes = parts.dropFirst().first ?? 0
        let seconds = parts.dropFirst(2).first ?? 0
        return min(max(hours * 60 + minutes + seconds / 60, 0), minutesPerDay)
    }

    /// Minutes since midnight as `HH:MM`, 1440 as `24:00`: `minutesToTime`.
    public static func time(minutes: Double) -> String {
        let value = Int(min(max(minutes.rounded(), 0), minutesPerDay))
        return String(format: "%02d:%02d", value / 60, value % 60)
    }

    /// A time as `HH:MM`. An end at midnight is the end of the day, `24:00`; a time with seconds
    /// keeps them: `normalizeScheduleTime`.
    public static func normalized(_ time: String, isEnd: Bool = false) -> String {
        let start = minutes(time)
        if isEnd, start == 0 || time == endOfDay {
            return self.time(minutes: minutesPerDay)
        }
        return start.rounded() == start ? self.time(minutes: start) : time
    }

    /// Whether a typed time is one: hours and minutes in range, `24:00` for an end only. The
    /// block editor's `isValidTime`.
    public static func isValid(_ time: String, isEnd: Bool = false) -> Bool {
        let parts = time.split(separator: ":", omittingEmptySubsequences: false).map { Int($0) }
        guard parts.count >= 2, let hours = parts[0], let minutes = parts[1] else {
            return false
        }
        return hours >= 0 && minutes >= 0 && minutes < 60 && (hours < 24 || (isEnd && hours == 24 && minutes == 0))
    }

    /// The end of the day as the time input shows it, which has no `24:00`: `endAsMidnight`.
    public static func endAsMidnight(_ time: String) -> String {
        time == "24:00" ? "00:00" : time
    }
}
