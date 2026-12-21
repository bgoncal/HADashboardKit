import Foundation

/// The date a `date` card writes: as its `date_format` says, piece by piece or in one of the
/// ready-made ways, or as "Wednesday, December 16" when it says nothing (`computeDateText`).
public enum DateCardText {
    public static func text(
        of date: Date,
        format: HADashboardDateFormat?,
        locale: Locale,
        timeZone: TimeZone
    ) -> String {
        switch format {
        case let .preset(preset) where preset != .unknown:
            return presetText(of: date, preset: preset, locale: locale, timeZone: timeZone)
        case let .parts(parts) where parts.contains(where: { $0 != .unknown }):
            return partsText(of: date, parts: parts, locale: locale, timeZone: timeZone)
        default:
            return formatted(date, template: "EEEEdMMMM", locale: locale, timeZone: timeZone)
        }
    }

    private static func presetText(
        of date: Date,
        preset: HADashboardDatePreset,
        locale: Locale,
        timeZone: TimeZone
    ) -> String {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.timeStyle = .none
        switch preset {
        case .iso:
            // ISO 8601 is fixed: Gregorian, Latin digits, in any language.
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.calendar = Calendar(identifier: .gregorian)
            formatter.dateFormat = "yyyy-MM-dd"
        case .short, .unknown:
            formatter.locale = locale
            formatter.dateStyle = .short
        case .medium:
            formatter.locale = locale
            formatter.dateStyle = .medium
        case .long:
            formatter.locale = locale
            formatter.dateStyle = .long
        case .full:
            formatter.locale = locale
            formatter.dateStyle = .full
        }
        return formatter.string(from: date)
    }

    /// Each piece in its own form, a space between two values and the separators as they are
    /// (`formatClockCardDate`).
    private static func partsText(
        of date: Date,
        parts: [HADashboardDatePart],
        locale: Locale,
        timeZone: TimeZone
    ) -> String {
        var text = ""
        var followsValue = false
        for part in parts {
            if let separator = separator(part) {
                text += separator
                followsValue = false
                continue
            }
            guard let template = template(part) else {
                continue
            }
            if followsValue {
                text += " "
            }
            text += formatted(date, template: template, locale: locale, timeZone: timeZone)
            followsValue = true
        }
        return text
    }

    private static func separator(_ part: HADashboardDatePart) -> String? {
        switch part {
        case .separatorDash: "-"
        case .separatorSlash: "/"
        case .separatorDot: "."
        // A comma always reads with a space after it.
        case .separatorComma: ", "
        case .separatorNewLine: "\n"
        default: nil
        }
    }

    private static func template(_ part: HADashboardDatePart) -> String? {
        switch part {
        case .weekdayShort: "EEE"
        case .weekdayLong: "EEEE"
        case .dayNumeric: "d"
        case .day2Digit: "dd"
        case .monthShort: "MMM"
        case .monthLong: "MMMM"
        case .monthNumeric: "M"
        case .month2Digit: "MM"
        case .year2Digit: "yy"
        case .yearNumeric: "y"
        default: nil
        }
    }

    private static func formatted(_ date: Date, template: String, locale: Locale, timeZone: TimeZone) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timeZone
        formatter.setLocalizedDateFormatFromTemplate(template)
        return formatter.string(from: date)
    }
}
