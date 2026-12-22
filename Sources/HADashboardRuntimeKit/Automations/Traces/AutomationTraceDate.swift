import Foundation

/// A trace's moments. The server writes them to the microsecond, and the order of a run's steps
/// is told from them, so they are read to the microsecond.
enum AutomationTraceDate {
    static func date(_ value: HADashboardValue?) -> Date? {
        guard let text = value?.stringValue else {
            return nil
        }
        return date(text)
    }

    static func date(_ text: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        guard let range = text.range(of: #"\.\d+"#, options: .regularExpression) else {
            return formatter.date(from: text)
        }
        var whole = text
        whole.removeSubrange(range)
        guard let date = formatter.date(from: whole), let fraction = Double("0" + text[range]) else {
            return nil
        }
        return date.addingTimeInterval(fraction)
    }
}
