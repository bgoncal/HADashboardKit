import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The server's dates, as it writes them.
struct ServerDateTests {
    @Test(arguments: [
        "2026-12-20T06:17:28.574846+00:00",
        "2026-12-20T06:17:28.574+00:00",
        "2026-12-20T06:17:28+00:00",
    ])
    func aDateIsReadWhateverItsFractionOfASecond(text: String) throws {
        let date = try #require(ServerDate.date(.string(text)))
        #expect(abs(date.timeIntervalSince1970 - 1_797_747_448.5) < 1)
    }

    @Test func secondsSince1970AreADate() {
        #expect(ServerDate.date(.number(0)) == Date(timeIntervalSince1970: 0))
        #expect(ServerDate.date(.string("never")) == nil)
        #expect(ServerDate.date(nil) == nil)
    }

    /// Every day of four centuries' worth of leap years, and the zones, as Foundation reads them.
    @Test func theServersOwnWayIsReadAsTheSystemDoes() throws {
        let formatter = ISO8601DateFormatter()
        for day in stride(from: -40000, to: 60000, by: 37) {
            let date = Date(timeIntervalSince1970: Double(day) * 86400 + Double(abs(day) * 7919 % 86400))
            let text = formatter.string(from: date)
            #expect(ServerDate.usualDate(text) == date, "\(text)")
        }
        for text in [
            "2024-02-29T23:59:59+00:00", "2000-02-29T00:00:00Z", "2026-12-31T23:30:00-05:30",
            "2027-01-01T00:15:00+14:00", "1999-12-31T12:00:00+01:00",
        ] {
            #expect(try ServerDate.usualDate(text) == #require(formatter.date(from: text)), "\(text)")
        }
    }

    @Test func fractionsOfASecondAreKeptToTheMillisecond() throws {
        let date = try #require(ServerDate.usualDate("1970-01-01T00:00:01.250000+00:00"))
        #expect(date.timeIntervalSince1970 == 1.25)
        #expect(ServerDate.usualDate("1970-01-01T00:00:01.5Z")?.timeIntervalSince1970 == 1.5)
        #expect(ServerDate.usualDate("1970-01-01T00:00:01.250999+00:00")?.timeIntervalSince1970 == 1.25)
    }

    @Test(arguments: [
        "", "2026", "2026-12-20", "2026-12-20 06:17:28+00:00", "2026-13-20T06:17:28Z", "2026-02-29T06:17:28Z",
        "2026-04-31T06:17:28Z", "2026-12-00T06:17:28Z", "2026-12-20T24:00:00Z", "2026-12-20T06:60:28Z",
        "2026-12-20T06:17:28", "2026-12-20T06:17:28.Z", "2026-12-20T06:17:28Zulu",
        "2026-12-20T06:17:28+0000", "2026-12-20T06:17:28+00:0x", "2026-12-20T06:17:28+25:00", "é026-12-20T06:17:28Z",
    ])
    func anythingElseIsLeftToTheSystem(text: String) {
        #expect(ServerDate.usualDate(text) == nil)
    }
}
