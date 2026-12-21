import Foundation

/// The server's dates: ISO 8601 text with or without fractions of a second, or seconds since 1970.
enum ServerDate {
    static func date(_ value: HADashboardValue?) -> Date? {
        if let seconds = value?.doubleValue {
            return Date(timeIntervalSince1970: seconds)
        }
        guard let text = value?.stringValue else {
            return nil
        }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        // The server writes microseconds, which the formatter does not read past milliseconds.
        let milliseconds = text.replacingOccurrences(
            of: #"(\.\d{3})\d+"#,
            with: "$1",
            options: .regularExpression
        )
        if let date = formatter.date(from: milliseconds) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: text)
    }
}
