import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// A schedule's week against the frontend's `src/data/schedule.ts`: how it is read, changed and
/// sent.
struct RegistriesScheduleWeekTests {
    private let listed: [String: HADashboardValue] = [
        "id": "heating",
        "name": "Heating",
        "monday": [
            ["from": "17:00:00", "to": "22:00:00"],
            ["from": "06:30:00", "to": "08:30:00"],
        ],
        "saturday": [["from": "20:00:00", "to": "00:00:00", "data": ["temperature": 21, "mode": "eco"]]],
        "sunday": [],
    ]

    private func block(_ from: String, _ to: String) -> RegistriesScheduleBlock {
        RegistriesScheduleBlock(from: from, to: to)
    }

    @Test func aWeekIsReadNormalizedAndSorted() {
        let week = RegistriesScheduleWeek(listed)
        #expect(week[.monday] == [block("06:30", "08:30"), block("17:00", "22:00")])
        #expect(week[.saturday] == [
            RegistriesScheduleBlock(from: "20:00", to: "24:00", data: ["temperature": 21, "mode": "eco"]),
        ])
        #expect(week[.sunday].isEmpty)
        // A day the server left out has no blocks.
        #expect(week[.tuesday].isEmpty)
        #expect(week.hasBlocks)
        #expect(!RegistriesScheduleWeek().hasBlocks)
        #expect(!RegistriesScheduleWeek(["name": "Empty", "monday": []]).hasBlocks)
    }

    @Test func aWeekIsSentAsItsSevenDays() {
        #expect(RegistriesScheduleWeek(listed).values == [
            "sunday": [],
            "monday": [["from": "06:30", "to": "08:30"], ["from": "17:00", "to": "22:00"]],
            "tuesday": [],
            "wednesday": [],
            "thursday": [],
            "friday": [],
            "saturday": [["from": "20:00", "to": "24:00", "data": ["temperature": 21, "mode": "eco"]]],
        ])
        // What is sent reads back the same.
        #expect(RegistriesScheduleWeek(RegistriesScheduleWeek(listed).values) == RegistriesScheduleWeek(listed))
    }

    @Test func blocksAreReadAndWritten() {
        #expect(RegistriesScheduleBlock(["from": "08:00", "to": "17:00"]) == block("08:00", "17:00"))
        #expect(RegistriesScheduleBlock(["from": "08:00"]) == nil)
        #expect(RegistriesScheduleBlock("08:00") == nil)
        #expect(block("08:00", "17:00").value == ["from": "08:00", "to": "17:00"])
        #expect(RegistriesScheduleBlock(from: "08:00", to: "17:00", data: ["on": true]).value
            == ["from": "08:00", "to": "17:00", "data": ["on": true]])
        #expect(block("08:00", "17:30").start == 480)
        #expect(block("08:00", "17:30").end == 1050)
    }

    @Test func additionalDataIsTextNumbersAndBooleans() {
        #expect(RegistriesScheduleBlock.isData(["mode": "eco", "temperature": 21.5, "on": true]))
        #expect(RegistriesScheduleBlock.isData([:]))
        #expect(!RegistriesScheduleBlock.isData(["list": [1, 2]]))
        #expect(!RegistriesScheduleBlock.isData(["nested": ["a": 1]]))
        #expect(!RegistriesScheduleBlock.isData(.object(["nothing": .null])))
        #expect(!RegistriesScheduleBlock.isData("eco"))
        #expect(!RegistriesScheduleBlock.isData([1, 2]))
    }

    @Test func aBlockIsPutOnDaysAndTakenFromWhereItWas() {
        let week = RegistriesScheduleWeek(listed)
        let added = week.applying(block("12:00", "13:00"), to: [.monday, .friday])
        #expect(added[.monday] == [block("06:30", "08:30"), block("12:00", "13:00"), block("17:00", "22:00")])
        #expect(added[.friday] == [block("12:00", "13:00")])
        // An edited block leaves its day and is only on the days chosen.
        let moved = week.applying(
            block("07:00", "09:00"),
            to: [.tuesday],
            replacing: RegistriesScheduleBlockRef(day: .monday, index: 0)
        )
        #expect(moved[.monday] == [block("17:00", "22:00")])
        #expect(moved[.tuesday] == [block("07:00", "09:00")])
    }

    @Test func aBlockIsRemovedADayCopiedAndADayCleared() {
        let week = RegistriesScheduleWeek(listed)
        #expect(week.removing(RegistriesScheduleBlockRef(day: .monday, index: 1))[.monday] == [
            block("06:30", "08:30"),
        ])
        #expect(week.removing(RegistriesScheduleBlockRef(day: .monday, index: 9)) == week)
        let copied = week.copying(.monday, to: [.saturday, .sunday, .monday])
        #expect(copied[.saturday] == week[.monday])
        #expect(copied[.sunday] == week[.monday])
        #expect(copied[.monday] == week[.monday])
        // Copying an empty day empties the others.
        #expect(week.copying(.sunday, to: [.monday])[.monday].isEmpty)
        #expect(week.clearing(.monday)[.monday].isEmpty)
        #expect(week.clearing(.monday)[.saturday] == week[.saturday])
    }

    @Test func blocksAreLookedUpByReference() {
        let week = RegistriesScheduleWeek(listed)
        #expect(week[RegistriesScheduleBlockRef(day: .monday, index: 1)] == block("17:00", "22:00"))
        #expect(week[RegistriesScheduleBlockRef(day: .monday, index: 2)] == nil)
        #expect(week[RegistriesScheduleBlockRef(day: .tuesday, index: 0)] == nil)
    }

    @Test func overlapsAreFoundByDay() {
        let week = RegistriesScheduleWeek(listed)
        #expect(week.conflictingDays(for: block("08:00", "09:00"), on: [.monday, .tuesday, .saturday]) == [.monday])
        // Touching is not overlapping.
        #expect(week.conflictingDays(for: block("08:30", "17:00"), on: [.monday]).isEmpty)
        #expect(week.conflictingDays(for: block("21:00", "24:00"), on: [.monday, .saturday]) == [.monday, .saturday])
        // The block being edited does not overlap itself.
        let source = RegistriesScheduleBlockRef(day: .monday, index: 0)
        #expect(week.conflictingDays(for: block("06:00", "09:00"), on: [.monday], replacing: source).isEmpty)
        #expect(week.conflictingDays(for: block("06:00", "18:00"), on: [.monday], replacing: source) == [.monday])
    }
}
