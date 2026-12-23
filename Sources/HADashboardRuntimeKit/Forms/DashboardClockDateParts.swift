import Foundation
import HADashboardKit

/// The frontend's `getClockCardDatePresetParts`: one of a clock's date formats as the parts a user
/// goes on from when they make it their own. What the parts cannot say, such as "de" in Spanish, is
/// left out.
public enum DashboardClockDateParts {
    /// The formats offered before the parts, `CLOCK_CARD_DATE_PRESETS`.
    public static let presets = ["short", "medium", "long", "full", "iso"]

    private static let separators: [String: HADashboardDatePart] = [
        "-": .separatorDash, "/": .separatorSlash, ".": .separatorDot, ",": .separatorComma, ", ": .separatorComma,
    ]

    public static func parts(of preset: String, locale: Locale) -> [HADashboardDatePart] {
        let styles: [String: DateFormatter.Style] = [
            "short": .short, "medium": .medium, "long": .long, "full": .full,
        ]
        guard let style = styles[preset] else {
            return [.yearNumeric, .separatorDash, .month2Digit, .separatorDash, .day2Digit]
        }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateStyle = style
        formatter.timeStyle = .none
        return parts(ofPattern: formatter.dateFormat ?? "")
    }

    /// The parts of a pattern of Unicode's, such as `EEEE, MMMM d, y`.
    static func parts(ofPattern pattern: String) -> [HADashboardDatePart] {
        var parts: [HADashboardDatePart] = []
        var literal = ""
        var isQuoted = false
        var index = pattern.startIndex
        func endLiteral() {
            if let separator = separators[literal], !parts.isEmpty {
                parts.append(separator)
            }
            literal = ""
        }
        while index < pattern.endIndex {
            let character = pattern[index]
            let end = pattern[index...].firstIndex { $0 != character } ?? pattern.endIndex
            let count = pattern.distance(from: index, to: end)
            if character == "'" {
                isQuoted.toggle()
                index = pattern.index(after: index)
            } else if isQuoted || !character.isLetter {
                literal.append(character)
                index = pattern.index(after: index)
            } else {
                endLiteral()
                part(character, count: count).map { parts.append($0) }
                index = end
            }
        }
        return parts
    }

    private static func part(_ field: Character, count: Int) -> HADashboardDatePart? {
        switch field {
        case "E", "c", "e":
            count == 4 ? .weekdayLong : .weekdayShort
        case "d":
            count == 2 ? .day2Digit : .dayNumeric
        case "M", "L":
            switch count {
            case 1: .monthNumeric
            case 2: .month2Digit
            case 4: .monthLong
            default: .monthShort
            }
        case "y", "u":
            count == 2 ? .year2Digit : .yearNumeric
        default:
            nil
        }
    }
}
