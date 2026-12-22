import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// A schedule's times against the frontend's `src/data/schedule.ts` and the block editor's rules.
struct RegistriesScheduleTimeTests {
    @Test func timesReadAsMinutesSinceMidnight() {
        #expect(RegistriesScheduleTime.minutes("08:00") == 480)
        #expect(RegistriesScheduleTime.minutes("08:30:00") == 510)
        #expect(RegistriesScheduleTime.minutes("08:00:30") == 480.5)
        #expect(RegistriesScheduleTime.minutes("24:00") == 1440)
        // Clamped to the day.
        #expect(RegistriesScheduleTime.minutes("30:00") == 1440)
        #expect(RegistriesScheduleTime.minutes("23:59:59.999999") < 1440)
    }

    @Test func minutesWriteAsHoursAndMinutes() {
        #expect(RegistriesScheduleTime.time(minutes: 0) == "00:00")
        #expect(RegistriesScheduleTime.time(minutes: 510) == "08:30")
        #expect(RegistriesScheduleTime.time(minutes: 1440) == "24:00")
        #expect(RegistriesScheduleTime.time(minutes: 2000) == "24:00")
    }

    @Test func timesAreNormalizedAsTheEditorNormalizesThem() {
        #expect(RegistriesScheduleTime.normalized("08:00:00") == "08:00")
        #expect(RegistriesScheduleTime.normalized("8:5") == "08:05")
        // Seconds only come from the API, and stay.
        #expect(RegistriesScheduleTime.normalized("08:00:30") == "08:00:30")
        // An end at midnight is the end of the day, as is Python's `time.max`.
        #expect(RegistriesScheduleTime.normalized("00:00:00", isEnd: true) == "24:00")
        #expect(RegistriesScheduleTime.normalized("23:59:59.999999", isEnd: true) == "24:00")
        #expect(RegistriesScheduleTime.normalized("00:00:00") == "00:00")
        #expect(RegistriesScheduleTime.normalized("17:00:00", isEnd: true) == "17:00")
    }

    @Test func typedTimesAreChecked() {
        #expect(RegistriesScheduleTime.isValid("08:00"))
        #expect(RegistriesScheduleTime.isValid("23:59"))
        #expect(!RegistriesScheduleTime.isValid("08:99"))
        #expect(!RegistriesScheduleTime.isValid("24:00"))
        #expect(RegistriesScheduleTime.isValid("24:00", isEnd: true))
        #expect(!RegistriesScheduleTime.isValid("24:01", isEnd: true))
        #expect(!RegistriesScheduleTime.isValid(""))
        #expect(!RegistriesScheduleTime.isValid("8"))
        #expect(!RegistriesScheduleTime.isValid("-1:00"))
    }

    @Test func theEndOfTheDayShowsAsMidnight() {
        #expect(RegistriesScheduleTime.endAsMidnight("24:00") == "00:00")
        #expect(RegistriesScheduleTime.endAsMidnight("17:00") == "17:00")
    }
}
