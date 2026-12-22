import Foundation

/// A length of time as triggers, conditions and actions write one: a number of seconds, a text
/// (`00:05:00`, `-01:00:00`) or its parts by name. The frontend's `createDurationData`.
public enum AutomationDuration {
    /// The parts of a duration written as text, as a duration field edits them, negative when it
    /// starts with a minus. `nil` for text that is not a duration (a template, for one).
    public static func parts(of text: String) -> HADashboardValue? {
        var body = text.trimmingCharacters(in: .whitespaces)
        let isNegative = body.hasPrefix("-")
        if isNegative || body.hasPrefix("+") {
            body.removeFirst()
        }
        let pieces = body.split(separator: ":", omittingEmptySubsequences: false)
        guard (2 ... 3).contains(pieces.count) else {
            return nil
        }
        let numbers = pieces.map { Double($0) }
        guard !numbers.contains(nil) else {
            return nil
        }
        let sign: Double = isNegative ? -1 : 1
        let seconds = numbers.count == 3 ? numbers[2] ?? 0 : 0
        var parts: [String: HADashboardValue] = [
            "hours": .number(sign * (numbers[0] ?? 0)),
            "minutes": .number(sign * (numbers[1] ?? 0)),
            "seconds": .number(sign * seconds.rounded(.down)),
        ]
        let milliseconds = ((seconds - seconds.rounded(.down)) * 1000).rounded()
        if milliseconds > 0 {
            parts["milliseconds"] = .number(sign * milliseconds)
        }
        return .object(parts)
    }

    /// A duration in a few words, `1:30:00` or `5 seconds`-like text being beyond what a row needs:
    /// `HH:MM:SS`, with its sign. `nil` when nothing, or nothing that reads as a duration, is
    /// written.
    public static func text(_ value: HADashboardValue?) -> String? {
        guard let value else {
            return nil
        }
        if case let .string(text) = value {
            return text.isEmpty ? nil : text
        }
        var total: Double
        if case let .number(seconds) = value {
            total = seconds
        } else if let object = value.objectValue {
            total = (object["days"]?.doubleValue ?? 0) * 86400 + (object["hours"]?.doubleValue ?? 0) * 3600
                + (object["minutes"]?.doubleValue ?? 0) * 60 + (object["seconds"]?.doubleValue ?? 0)
                + (object["milliseconds"]?.doubleValue ?? 0) / 1000
        } else {
            return nil
        }
        if total == 0 {
            return nil
        }
        let sign = total < 0 ? "-" : ""
        total = abs(total)
        let whole = Int(total)
        return String(format: "%@%d:%02d:%02d", sign, whole / 3600, whole / 60 % 60, whole % 60)
    }

    /// The keys under which elements keep a duration.
    static let keys: Set<String> = ["for", "offset", "delay", "timeout", "after_offset", "before_offset"]

    /// An element's own keys as a form shows them: a duration written as text becomes its parts,
    /// which is what a duration field edits. Everything else is as written.
    public static func formData(_ fields: [String: HADashboardValue]) -> [String: HADashboardValue] {
        var data = fields
        for key in keys {
            if case let .string(text) = fields[key], let parts = parts(of: text) {
                data[key] = parts
            }
        }
        return data
    }

    /// What a form's data changes in an element: the keys whose value is no longer what the form
    /// was shown. A duration the form did not touch keeps the way it was written.
    public static func merge(
        _ data: [String: HADashboardValue],
        into fields: [String: HADashboardValue]
    ) -> [String: HADashboardValue] {
        let shown = formData(fields)
        var merged = fields
        for key in Set(data.keys).union(shown.keys) where data[key] != shown[key] {
            merged[key] = data[key]
        }
        return merged
    }
}
