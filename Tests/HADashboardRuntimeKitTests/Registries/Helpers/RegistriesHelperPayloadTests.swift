import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What each helper form sends, against what the frontend's forms fire and its dialog and
/// settings tab send (`createInputBoolean` and its like, `HELPERS_CRUD[...].update`).
struct RegistriesHelperPayloadTests {
    /// What the form of a new helper sends once `changes` were made in it.
    private func created(_ domain: HelperDomain, _ changes: [String: HADashboardValue?]) -> [String: HADashboardValue] {
        RegistriesHelperForm.values(edited(RegistriesHelperForm.initialData(for: domain), changes), domain: domain)
    }

    /// What the form of a listed helper sends once `changes` were made in it.
    private func updated(
        _ domain: HelperDomain,
        _ item: [String: HADashboardValue],
        _ changes: [String: HADashboardValue?] = [:]
    ) -> [String: HADashboardValue] {
        RegistriesHelperForm.values(
            edited(RegistriesHelperForm.data(of: item, domain: domain), changes),
            domain: domain,
            item: item
        )
    }

    private func edited(
        _ data: [String: HADashboardValue],
        _ changes: [String: HADashboardValue?]
    ) -> [String: HADashboardValue] {
        var data = data
        for (key, value) in changes {
            data[key] = value
        }
        return data
    }

    // MARK: Requests

    @Test func aNewHelperIsCreatedAndAListedOneUpdatedByItsId() {
        let create = RegistriesHelperForm.request(["name": "Guest mode", "initial": "restore"], domain: .inputBoolean)
        #expect(create == .createHelper(.inputBoolean, values: ["name": "Guest mode"]))
        #expect(create.command == "input_boolean/create")
        #expect(create.data == ["name": "Guest mode"])

        let item: [String: HADashboardValue] = ["id": "guest_mode", "name": "Guest mode", "icon": "mdi:account"]
        let update = RegistriesHelperForm.request(
            ["name": "Guests", "icon": "mdi:account", "initial": "restore"],
            domain: .inputBoolean,
            item: item
        )
        #expect(update == .updateHelper(
            .inputBoolean,
            id: "guest_mode",
            changes: ["name": "Guests", "icon": "mdi:account"]
        ))
        #expect(update.command == "input_boolean/update")
        #expect(update.data == ["input_boolean_id": "guest_mode", "name": "Guests", "icon": "mdi:account"])
        for domain in HelperDomain.allCases {
            let request = RegistriesHelperForm.request(["name": "A"], domain: domain, item: ["id": "a", "name": "A"])
            #expect(request.command == "\(domain.rawValue)/update")
            #expect(request.data["\(domain.rawValue)_id"] == "a")
        }
    }

    @Test func aHelperCopiedFromAnotherIsCreatedWithItsValues() {
        // `_duplicateHelper`: the helper without its id, under a new name.
        let item: [String: HADashboardValue] = ["name": "Mode (Copy)", "options": ["Home", "Away"]]
        let data = RegistriesHelperForm.data(of: item, domain: .inputSelect)
        #expect(RegistriesHelperForm.request(data, domain: .inputSelect, item: item)
            == .createHelper(.inputSelect, values: ["name": "Mode (Copy)", "options": ["Home", "Away"]]))
    }

    @Test func whatIsNotOfTheHelperIsNotSent() {
        #expect(created(.inputButton, ["name": "Bell", "area": "kitchen", "has_blocks": true]) == ["name": "Bell"])
    }

    // MARK: Each form

    @Test func toggle() {
        #expect(created(.inputBoolean, ["name": "Guest"]) == ["name": "Guest"])
        #expect(created(.inputBoolean, ["name": "Guest", "icon": "mdi:account", "initial": "on"])
            == ["name": "Guest", "icon": "mdi:account", "initial": true])
        #expect(created(.inputBoolean, ["name": "Guest", "initial": "off"]) == ["name": "Guest", "initial": false])
        let item: [String: HADashboardValue] = ["id": "guest", "name": "Guest", "icon": "mdi:account", "initial": true]
        // Nothing changed: the helper as listed, without its id.
        #expect(updated(.inputBoolean, item) == ["name": "Guest", "icon": "mdi:account", "initial": true])
        // "Restore previous state" takes `initial` out; an emptied icon is taken out too.
        #expect(updated(.inputBoolean, item, ["initial": "restore", "icon": nil]) == ["name": "Guest"])
    }

    @Test func button() {
        #expect(created(.inputButton, ["name": "Bell", "icon": "mdi:bell"]) == ["name": "Bell", "icon": "mdi:bell"])
        #expect(updated(.inputButton, ["id": "bell", "name": "Bell", "icon": "mdi:bell"], ["icon": ""])
            == ["name": "Bell"])
    }

    @Test func dateAndTime() {
        // The form shows "Date" for a new helper and writes it once anything is typed.
        #expect(created(.inputDatetime, ["name": "Wake up"]) == ["name": "Wake up", "has_date": true])
        #expect(created(.inputDatetime, ["name": "Wake up", "mode": "time"])
            == ["name": "Wake up", "has_time": true, "has_date": false])
        #expect(created(.inputDatetime, ["name": "Wake up", "mode": "datetime"])
            == ["name": "Wake up", "has_time": true, "has_date": true])
        let item: [String: HADashboardValue] = ["id": "wake", "name": "Wake up", "has_date": false, "has_time": true]
        #expect(updated(.inputDatetime, item) == ["name": "Wake up", "has_date": false, "has_time": true])
        #expect(updated(.inputDatetime, item, ["mode": "date"])
            == ["name": "Wake up", "has_date": true, "has_time": false])
    }

    @Test func number() {
        // A new number is `{min: 0, max: 100}` before anything is typed; its mode and step are the
        // server's unless changed.
        #expect(created(.inputNumber, ["name": "Target"]) == ["name": "Target", "min": 0, "max": 100])
        #expect(created(.inputNumber, [
            "name": "Target", "min": 15, "max": 25, "mode": "box", "step": 0.5, "device_class": "temperature",
            "unit_of_measurement": "°C",
        ]) == [
            "name": "Target", "min": 15, "max": 25, "mode": "box", "step": 0.5, "device_class": "temperature",
            "unit_of_measurement": "°C",
        ])
        // `Number("")`: an emptied number is 0.
        #expect(created(.inputNumber, ["name": "Target", "max": nil, "step": nil])
            == ["name": "Target", "min": 0, "max": 0, "step": 0])
        let item: [String: HADashboardValue] = [
            "id": "target", "name": "Target", "min": 15, "max": 25, "step": 0.5, "mode": "slider",
            "unit_of_measurement": "°C",
        ]
        #expect(updated(.inputNumber, item, ["mode": "box", "unit_of_measurement": nil, "max": 30]) == [
            "name": "Target", "min": 15, "max": 30, "step": 0.5, "mode": "box",
        ])
    }

    @Test func dropdown() {
        #expect(created(.inputSelect, ["name": "Mode"]) == ["name": "Mode"])
        #expect(created(.inputSelect, ["name": "Mode", "options": ["Home", "Away"]])
            == ["name": "Mode", "options": ["Home", "Away"]])
        let item: [String: HADashboardValue] = ["id": "mode", "name": "Mode", "options": ["Home", "Away", "Night"]]
        #expect(updated(.inputSelect, item, ["options": ["Night", "Home"]])
            == ["name": "Mode", "options": ["Night", "Home"]])
        #expect(updated(.inputSelect, item, ["options": []]) == ["name": "Mode", "options": []])
    }

    @Test func text() {
        #expect(created(.inputText, ["name": "Note"]) == ["name": "Note"])
        #expect(created(.inputText, ["name": "Note", "min": 3, "max": 20, "mode": "password", "pattern": "[a-z]+"])
            == ["name": "Note", "min": 3, "max": 20, "mode": "password", "pattern": "[a-z]+"])
        let item: [String: HADashboardValue] = [
            "id": "note", "name": "Note", "min": 0, "max": 50, "mode": "text", "pattern": "[a-z]+",
        ]
        // An emptied length or pattern is taken out.
        #expect(updated(.inputText, item, ["max": nil, "pattern": nil]) == ["name": "Note", "min": 0, "mode": "text"])
    }

    @Test func counter() {
        #expect(created(.counter, ["name": "Coffees"]) == ["name": "Coffees"])
        #expect(created(.counter, [
            "name": "Coffees", "minimum": 0, "maximum": 10, "initial": 2, "step": 5, "restore": false,
        ]) == ["name": "Coffees", "minimum": 0, "maximum": 10, "initial": 2, "step": 5, "restore": false])
        // An emptied number is taken out, as `delete newValue[configValue]`.
        #expect(created(.counter, ["name": "Coffees", "initial": nil, "step": nil]) == ["name": "Coffees"])
        let item: [String: HADashboardValue] = [
            "id": "coffees", "name": "Coffees", "initial": 0, "step": 1, "restore": true, "minimum": .null,
            "maximum": 10,
        ]
        #expect(updated(.counter, item) == [
            "name": "Coffees", "initial": 0, "step": 1, "restore": true, "minimum": .null, "maximum": 10,
        ])
        #expect(updated(.counter, item, ["maximum": nil, "minimum": 1]) == [
            "name": "Coffees", "initial": 0, "step": 1, "restore": true, "minimum": 1,
        ])
    }

    @Test func timer() {
        #expect(created(.timer, ["name": "Laundry"]) == ["name": "Laundry"])
        // `ha-duration-input` fires hours, minutes and seconds.
        #expect(created(.timer, [
            "name": "Laundry", "duration": ["hours": 1, "minutes": 30, "seconds": 0], "restore": true,
        ]) == ["name": "Laundry", "duration": ["hours": 1, "minutes": 30, "seconds": 0], "restore": true])
        let item: [String: HADashboardValue] = [
            "id": "laundry", "name": "Laundry", "duration": "1:30:00", "restore": false,
        ]
        // A duration left alone stays as the server wrote it.
        #expect(updated(.timer, item, ["name": "Washing"])
            == ["name": "Washing", "duration": "1:30:00", "restore": false])
        #expect(updated(.timer, item, ["duration": ["hours": 0, "minutes": 45, "seconds": 0]])
            == ["name": "Laundry", "duration": ["hours": 0, "minutes": 45, "seconds": 0], "restore": false])
    }

    @Test func schedule() {
        let workday: HADashboardValue = [["from": "08:00", "to": "17:00"]]
        // `{ ...item, ...week }`: the seven days.
        #expect(created(.schedule, ["name": "Heating", "monday": workday, "tuesday": workday]) == [
            "name": "Heating", "sunday": [], "monday": workday, "tuesday": workday, "wednesday": [], "thursday": [],
            "friday": [], "saturday": [],
        ])
        let item: [String: HADashboardValue] = [
            "id": "heating",
            "name": "Heating",
            "monday": [["from": "08:00:00", "to": "17:00:00"]],
            "saturday": [["from": "20:00:00", "to": "00:00:00", "data": ["temperature": 21]]],
        ]
        // The name alone changed: the days as the server listed them.
        #expect(updated(.schedule, item, ["name": "Warmth"]) == [
            "name": "Warmth",
            "monday": [["from": "08:00:00", "to": "17:00:00"]],
            "saturday": [["from": "20:00:00", "to": "00:00:00", "data": ["temperature": 21]]],
        ])
        // A day changed: the whole week, its times as the editor writes them.
        #expect(updated(.schedule, item, ["monday": []]) == [
            "name": "Heating", "sunday": [], "monday": [], "tuesday": [], "wednesday": [], "thursday": [],
            "friday": [],
            "saturday": [["from": "20:00", "to": "24:00", "data": ["temperature": 21]]],
        ])
    }

    // MARK: Rules

    @Test func aHelperNeedsANameAndANewScheduleATimeBlock() {
        for domain in HelperDomain.allCases where domain != .schedule {
            #expect(!RegistriesHelperForm.canSave([:], domain: domain, isNew: true))
            #expect(!RegistriesHelperForm.canSave(["name": "  "], domain: domain, isNew: false))
            #expect(RegistriesHelperForm.canSave(["name": "A"], domain: domain, isNew: true))
        }
        let block: HADashboardValue = [["from": "08:00", "to": "17:00"]]
        #expect(!RegistriesHelperForm.canSave(["name": "A"], domain: .schedule, isNew: true))
        #expect(RegistriesHelperForm.canSave(["name": "A", "friday": block], domain: .schedule, isNew: true))
        #expect(RegistriesHelperForm.canSave(["name": "A"], domain: .schedule, isNew: false))
    }

    @Test func theEntityOfANewHelperIsTheOneWithItsIdAsUniqueId() {
        let entry: HADashboardValue = ["entity_id": "timer.laundry", "platform": "timer", "unique_id": "laundry"]
        #expect(RegistriesHelperForm.isEntity(entry, ofHelper: "laundry", domain: .timer))
        #expect(!RegistriesHelperForm.isEntity(entry, ofHelper: "laundry", domain: .counter))
        #expect(!RegistriesHelperForm.isEntity(entry, ofHelper: "laundry_2", domain: .timer))
        #expect(!RegistriesHelperForm.isEntity(nil, ofHelper: "laundry", domain: .timer))
    }
}
