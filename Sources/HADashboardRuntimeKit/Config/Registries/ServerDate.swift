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
        return usualDate(text) ?? formatter.date(from: text)
    }

    /// Reads what the formatter's options allow, for a date that is not written as the server writes them.
    private static let formatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    // MARK: - The server's own way

    private static let secondsPerDay = 86400
    private static let digits = UInt8(ascii: "0") ... UInt8(ascii: "9")

    /// A date as Python writes it, `2026-12-20T06:17:28.574846+00:00`, or with a `Z`: read digit by digit, as
    /// a list of thousands has as many and the formatter takes a hundred times longer over each. `nil` for
    /// anything else.
    static func usualDate(_ text: String) -> Date? {
        let bytes = Array(text.utf8)
        func number(_ range: Range<Int>) -> Int? {
            guard range.upperBound <= bytes.count else {
                return nil
            }
            var result = 0
            for byte in bytes[range] {
                guard digits.contains(byte) else {
                    return nil
                }
                result = result * 10 + Int(byte - digits.lowerBound)
            }
            return result
        }
        func has(_ character: Unicode.Scalar, at index: Int) -> Bool {
            index < bytes.count && bytes[index] == UInt8(ascii: character)
        }
        guard let year = number(0 ..< 4), has("-", at: 4), let month = number(5 ..< 7), has("-", at: 7),
              let day = number(8 ..< 10), has("T", at: 10), let hour = number(11 ..< 13), has(":", at: 13),
              let minute = number(14 ..< 16), has(":", at: 16), let second = number(17 ..< 19),
              (1 ... 12).contains(month), (1 ... daysInMonth(month, year: year)).contains(day),
              hour < 24, minute < 60, second < 60 else {
            return nil
        }
        var index = 19
        var fraction = 0.0
        if has(".", at: index) {
            let start = index + 1
            index = bytes[start...].firstIndex { !digits.contains($0) } ?? bytes.count
            // To the millisecond, as the formatter reads them: the server writes microseconds.
            let end = min(index, start + 3)
            guard index > start, let value = number(start ..< end) else {
                return nil
            }
            fraction = Double(value) / pow(10, Double(end - start))
        }
        guard let offset = offset(from: index, count: bytes.count, has: has, number: number) else {
            return nil
        }
        let days = days(toYear: year, month: month, day: day)
        let seconds = days * secondsPerDay + hour * 3600 + minute * 60 + second - offset
        return Date(timeIntervalSince1970: Double(seconds) + fraction)
    }

    /// The seconds a zone is ahead: `Z`, or `+01:00` to the end of the text.
    private static func offset(
        from index: Int,
        count: Int,
        has: (Unicode.Scalar, Int) -> Bool,
        number: (Range<Int>) -> Int?
    ) -> Int? {
        if has("Z", index), count == index + 1 {
            return 0
        }
        guard count == index + 6, has("+", index) || has("-", index), has(":", index + 3),
              let hours = number(index + 1 ..< index + 3), let minutes = number(index + 4 ..< index + 6),
              hours < 24, minutes < 60 else {
            return nil
        }
        let seconds = hours * 3600 + minutes * 60
        return has("-", index) ? -seconds : seconds
    }

    private static func isLeap(_ year: Int) -> Bool {
        year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
    }

    private static func daysInMonth(_ month: Int, year: Int) -> Int {
        switch month {
        case 2: isLeap(year) ? 29 : 28
        case 4, 6, 9, 11: 30
        default: 31
        }
    }

    /// The days from 1 January 1970, in the calendar every server uses.
    private static func days(toYear year: Int, month: Int, day: Int) -> Int {
        // Years that start in March, so that a leap day is the last of one.
        let shifted = month > 2 ? year : year - 1
        let dayOfYear = (153 * (month > 2 ? month - 3 : month + 9) + 2) / 5 + day - 1
        return 365 * shifted + shifted / 4 - shifted / 100 + shifted / 400 + dayOfYear - 719_468
    }
}
