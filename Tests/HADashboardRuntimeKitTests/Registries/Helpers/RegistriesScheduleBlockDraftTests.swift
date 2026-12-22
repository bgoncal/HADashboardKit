import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The block editor's draft against `ha-schedule-block-editor`: what it starts as, the block it
/// makes, what is wrong with it and when it has changes.
struct RegistriesScheduleBlockDraftTests {
    private let week = RegistriesScheduleWeek([
        "monday": [["from": "06:30:00", "to": "08:30:00"], ["from": "17:00:00", "to": "00:00:00"]],
    ])
    private let evening = RegistriesScheduleBlockRef(day: .monday, index: 1)

    @Test func aNewBlockIsFromEightToFiveOnNoDay() {
        let draft = RegistriesScheduleBlockDraft()
        #expect(draft.from == "08:00")
        #expect(draft.to == "17:00")
        #expect(draft.days.isEmpty)
        #expect(draft.data == nil)
        #expect(draft.block == RegistriesScheduleBlock(from: "08:00", to: "17:00"))
    }

    @Test func aBlockOfTheWeekStartsOnItsDayWithItsEndAsMidnight() throws {
        let block = try #require(week[evening])
        let draft = RegistriesScheduleBlockDraft(block: block, source: evening)
        #expect(draft.from == "17:00")
        #expect(draft.to == "00:00")
        #expect(draft.days == [.monday])
        // Midnight as an end is the end of the day again in the block it makes.
        #expect(draft.block == RegistriesScheduleBlock(from: "17:00", to: "24:00"))
        #expect(!draft.isDirty(from: block, source: evening))
        #expect(draft.problem(in: week, replacing: evening) == nil)
    }

    @Test func emptyDataIsLeftOutOfTheBlock() {
        var draft = RegistriesScheduleBlockDraft()
        draft.data = [:]
        #expect(draft.block.data == nil)
        draft.data = ["temperature": 21]
        #expect(draft.block.data == ["temperature": 21])
        #expect(draft.isDataValid)
        draft.data = ["list": [1]]
        #expect(!draft.isDataValid)
        draft.data = "text"
        #expect(!draft.isDataValid)
        draft.data = nil
        #expect(draft.isDataValid)
    }

    @Test func problemsAreFoundInTheEditorsOrder() {
        var draft = RegistriesScheduleBlockDraft()
        draft.from = ""
        #expect(draft.problem(in: week) == .invalidTime)
        draft.from = "18:00"
        #expect(draft.problem(in: week) == .endBeforeStart)
        draft.to = "18:00"
        #expect(draft.problem(in: week) == .endBeforeStart)
        draft.to = "19:00"
        #expect(draft.problem(in: week) == .noDays)
        draft.days = [.monday, .tuesday]
        #expect(draft.problem(in: week) == .overlap([.monday]))
        draft.days = [.tuesday]
        #expect(draft.problem(in: week) == nil)
        // An end at midnight is the end of the day, after any start.
        draft.to = "00:00"
        #expect(draft.problem(in: week) == nil)
        #expect(draft.block.to == "24:00")
    }

    @Test func aDraftIsAppliedOnceNothingIsWrongWithItOrItsData() {
        var draft = RegistriesScheduleBlockDraft()
        #expect(!draft.isValid(in: week))
        #expect(draft.applied(to: week) == nil)
        draft.days = [.friday]
        #expect(draft.isValid(in: week))
        #expect(draft.applied(to: week)?[.friday] == [RegistriesScheduleBlock(from: "08:00", to: "17:00")])
        draft.data = ["list": [1]]
        #expect(!draft.isValid(in: week))
        #expect(draft.applied(to: week) == nil)
    }

    @Test func anEditedBlockMovesToTheDaysChosen() throws {
        let block = try #require(week[evening])
        var draft = RegistriesScheduleBlockDraft(block: block, source: evening)
        draft.from = "18:00"
        draft.days = [.tuesday]
        #expect(draft.isDirty(from: block, source: evening))
        let applied = try #require(draft.applied(to: week, replacing: evening))
        #expect(applied[.monday] == [RegistriesScheduleBlock(from: "06:30", to: "08:30")])
        #expect(applied[.tuesday] == [RegistriesScheduleBlock(from: "18:00", to: "24:00")])
    }
}
