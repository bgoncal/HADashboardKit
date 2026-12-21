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
}
