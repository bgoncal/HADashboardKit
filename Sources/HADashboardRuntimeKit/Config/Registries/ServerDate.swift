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
        if let date = formatter.date(from: text) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: text)
    }
}
