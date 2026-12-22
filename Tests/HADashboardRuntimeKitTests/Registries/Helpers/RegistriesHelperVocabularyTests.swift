import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The fixed vocabularies of the helper forms, named as the frontend and the server name them.
struct RegistriesHelperVocabularyTests {
    @Test func vocabulariesAreNamedAsTheFormsNameThem() {
        #expect(RegistriesHelperInitialState.allCases.map(\.rawValue) == ["restore", "on", "off", "unknown"])
        #expect(RegistriesHelperDateTimeMode.allCases.map(\.rawValue) == ["date", "time", "datetime", "unknown"])
        #expect(RegistriesHelperNumberMode.allCases.map(\.rawValue) == ["slider", "box", "unknown"])
        #expect(RegistriesHelperTextMode.allCases.map(\.rawValue) == ["text", "password", "unknown"])
        #expect(RegistriesScheduleWeekday.allCases.map(\.rawValue) == [
            "sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday",
        ])
    }

    @Test func aTogglesInitialShowsAsItsRadio() {
        #expect(RegistriesHelperInitialState(initial: nil) == .restore)
        #expect(RegistriesHelperInitialState(initial: .null) == .restore)
        #expect(RegistriesHelperInitialState(initial: true) == .on)
        #expect(RegistriesHelperInitialState(initial: false) == .off)
    }

    @Test func aDateAndTimeShowsAsItsRadio() {
        #expect(RegistriesHelperDateTimeMode(hasDate: true, hasTime: true) == .datetime)
        #expect(RegistriesHelperDateTimeMode(hasDate: false, hasTime: true) == .time)
        #expect(RegistriesHelperDateTimeMode(hasDate: true, hasTime: false) == .date)
        // Neither shows as a date, which the form then writes.
        #expect(RegistriesHelperDateTimeMode(hasDate: false, hasTime: false) == .date)
        #expect(RegistriesHelperDateTimeMode.allCases.map(\.hasDate) == [true, false, true, false])
        #expect(RegistriesHelperDateTimeMode.allCases.map(\.hasTime) == [false, true, true, false])
    }

    @Test func theWeekStartsWhereTheUsersDoes() {
        #expect(RegistriesScheduleWeekday.ordered(firstWeekday: 1) == RegistriesScheduleWeekday.allCases)
        #expect(RegistriesScheduleWeekday.ordered(firstWeekday: 2) == [
            .monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday,
        ])
        #expect(RegistriesScheduleWeekday.ordered(firstWeekday: 7).first == .saturday)
        #expect(RegistriesScheduleWeekday.allCases.map(\.index) == [0, 1, 2, 3, 4, 5, 6])
    }

    @Test func wordsAreTheFrontends() {
        let strings = RegistriesHelperStrings()
        #expect(HelperDomain.allCases.map(strings.typeName) == [
            "Toggle", "Button", "Text", "Number", "Date and/or time", "Dropdown", "Counter", "Timer", "Schedule",
        ])
        #expect(strings.createPlatform("Toggle") == "Create Toggle")
        #expect(strings.deleteConfirmText("Guest mode") == "Are you sure you want to delete Guest mode?")
        #expect(strings.platformNotLoaded("timer") == "The timer integration is not loaded. Please add it to "
            + "your configuration either by adding 'default_config:' or 'timer:'.")
        #expect(strings.errorSavingEntity("Entity not found") == "Error updating entity: Entity not found")
        #expect(strings.scheduleCopyDayTitle("Monday") == "Copy Monday")
        #expect(strings.scheduleDayOptions("Monday") == "Options for Monday")
        #expect(strings.scheduleErrorOverlap("Monday and Friday")
            == "This time block overlaps with another one on Monday and Friday.")
        #expect(strings.scheduleBlockLabel("Monday", "8:00 AM", "5:00 PM") == "Monday, 8:00 AM to 5:00 PM")
        #expect(strings.scheduleBlockLabelWithData("Monday", "8:00 AM", "5:00 PM")
            == "Monday, 8:00 AM to 5:00 PM, with additional data")
    }
}
