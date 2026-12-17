import Foundation
import HADashboardKit
import Testing

/// `time` conditions hold when the frontend's `checkTimeInRange` would; `location` conditions
/// are read and left to whoever knows where the user is.
struct TimeAndLocationConditionTests {
    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Amsterdam") ?? .gmt
        return calendar
    }()

    /// 2026-12-17 is a Thursday.
    private func context(hour: Int, minute: Int = 0, day: Int = 17) -> HADashboardConditionContext {
        let now = Self.calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))
        return HADashboardConditionContext(state: { _ in nil }, now: now, calendar: Self.calendar)
    }

    @Test func aTimeConditionIsReadWithItsWindowAndDays() throws {
        let time = try condition(yaml: "condition: time\nafter: '08:00'\nbefore: '22:30:00'\nweekdays: [mon, thu]")
        #expect(time == .time(after: "08:00", before: "22:30:00", weekdays: ["mon", "thu"]))
    }

    @Test func aWindowHoldsFromItsStartToItsEndBothIncluded() throws {
        let window = try condition(yaml: "condition: time\nafter: '08:00'\nbefore: '22:00'")
        #expect(window.isMet(in: context(hour: 8)))
        #expect(window.isMet(in: context(hour: 12)))
        #expect(window.isMet(in: context(hour: 22)))
        #expect(!window.isMet(in: context(hour: 7, minute: 59)))
        #expect(!window.isMet(in: context(hour: 22, minute: 1)))
    }

    @Test func aWindowThatEndsBeforeItStartsRunsOverMidnight() throws {
        let night = try condition(yaml: "condition: time\nafter: '22:00'\nbefore: '06:00'")
        #expect(night.isMet(in: context(hour: 23)))
        #expect(night.isMet(in: context(hour: 3)))
        #expect(!night.isMet(in: context(hour: 12)))
    }

    @Test func aWindowWithOneEndIsOpenAtTheOther() throws {
        #expect(try condition(yaml: "condition: time\nafter: '08:00'").isMet(in: context(hour: 23)))
        #expect(try !condition(yaml: "condition: time\nafter: '08:00'").isMet(in: context(hour: 7)))
        #expect(try condition(yaml: "condition: time\nbefore: '08:00'").isMet(in: context(hour: 7)))
        #expect(try !condition(yaml: "condition: time\nbefore: '08:00'").isMet(in: context(hour: 9)))
    }

    @Test func theDaysOfTheWeekLimitTheWindow() throws {
        let weekend = try condition(yaml: "condition: time\nweekdays: [sat, sun]")
        #expect(!weekend.isMet(in: context(hour: 12)))
        #expect(weekend.isMet(in: context(hour: 12, day: 19)))
        #expect(weekend.isMet(in: context(hour: 12, day: 20)))
    }

    @Test func aTimeConditionWithNoMomentToCheckNeverHolds() throws {
        let window = try condition(yaml: "condition: time\nafter: '00:00'")
        #expect(!window.isMet(in: HADashboardConditionContext(state: { _ in nil })))
    }

    @Test func aLocationConditionIsReadAndNeverHoldsHere() throws {
        let location = try condition(yaml: """
        condition: location
        locations: [zone.home, zone.work]
        match_mode: any_zone
        away: false
        target:
          entity_id: person.bruno
        """)
        guard case let .location(read) = location else {
            Issue.record("not a location condition")
            return
        }
        #expect(read.locations == ["zone.home", "zone.work"])
        #expect(read.matchMode == .anyZone)
        #expect(read.isAway == false)
        #expect(read.target?.entityIds == ["person.bruno"])
        #expect(!location.isMet(in: context(hour: 12)))
    }

    @Test func oneConditionAloneIsAListOfOne() throws {
        let both = try condition(yaml: "condition: and\nconditions:\n  condition: time\n  after: '08:00'")
        #expect(both == .and([.time(after: "08:00", before: nil, weekdays: [])]))
    }
}
