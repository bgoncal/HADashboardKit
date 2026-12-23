import Foundation
@testable import HADashboardPanelsKit
import Testing

struct DashboardLogTimeFormatTests {
    /// 2026-01-15, 23:30 in UTC: already the next day in Tokyo.
    private let logged = Date(timeIntervalSince1970: 1_768_519_800)

    private func string(now: Date, timeZone: String) throws -> String {
        try DashboardLogTimeFormat(
            locale: Locale(identifier: "en_US"),
            now: now,
            timeZone: #require(TimeZone(identifier: timeZone))
        )
        .string(logged)
        .replacingOccurrences(of: "\u{202F}", with: " ")
    }

    @Test func theTimeIsWrittenInTheZone() throws {
        let now = logged.addingTimeInterval(600)
        #expect(try string(now: now, timeZone: "UTC") == "11:30:00 PM")
        #expect(try string(now: now, timeZone: "Asia/Tokyo") == "8:30:00 AM")
    }

    @Test func theDateIsWrittenOnceTheDayIsOverInTheZone() throws {
        let now = logged.addingTimeInterval(3600)
        #expect(try string(now: now, timeZone: "UTC") == "Jan 15, 2026 at 11:30:00 PM")
        #expect(try string(now: now, timeZone: "Asia/Tokyo") == "8:30:00 AM")
    }
}
