import Foundation

/// Dates as the developer tools send them to the server.
public enum ToolsDate {
    /// A date as JavaScript's `toISOString` writes it: UTC, with milliseconds
    /// (`2026-12-22T09:30:00.000Z`).
    public static func iso(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter.string(from: date)
    }
}
