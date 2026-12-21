import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// How a `date` card writes the day, as the frontend's `computeDateText` does.
struct DateCardTextTests {
    /// Wednesday 16 December 2026, 23:30 UTC: already Thursday east of it.
    private static let date = Date(timeIntervalSince1970: 1_797_463_800)
    private static let utc = TimeZone(identifier: "UTC") ?? .gmt
    private static let english = Locale(identifier: "en_US")

    private func text(_ format: HADashboardDateFormat?, timeZone: TimeZone = utc) -> String {
        DateCardText.text(of: Self.date, format: format, locale: Self.english, timeZone: timeZone)
    }

    @Test func withNoFormatItIsTheWeekdayTheDayAndTheMonth() {
        #expect(text(nil) == "Wednesday, December 16")
        #expect(text(nil, timeZone: TimeZone(identifier: "Europe/Amsterdam") ?? .gmt) == "Thursday, December 17")
    }

    @Test func thePresetsAreTheLocalesStyles() throws {
        let card = { (format: String) throws -> HADashboardDateFormat? in
            guard case let .date(date) = try HADashboardParser.card(yaml: "type: date\ndate_format: \(format)").content else {
                return nil
            }
            return date.dateFormat
        }
        try #expect(text(card("short")) == "12/16/26")
        try #expect(text(card("long")) == "December 16, 2026")
        try #expect(text(card("iso")) == "2026-12-16")
    }

    @Test func piecesAreWrittenEachAloneWithASpaceBetweenTwoValues() {
        #expect(text(.parts([.weekdayShort, .separatorComma, .dayNumeric, .monthLong])) == "Wed, 16 December")
        #expect(text(.parts([.day2Digit, .separatorDot, .month2Digit, .separatorDot, .yearNumeric])) == "16.12.2026")
        #expect(text(.parts([.weekdayLong, .separatorNewLine, .year2Digit])) == "Wednesday\n26")
    }

    @Test func piecesNotKnownAreLeftOut() {
        #expect(text(.parts([.unknown, .dayNumeric])) == "16")
        #expect(text(.parts([.unknown])) == "Wednesday, December 16")
    }
}
