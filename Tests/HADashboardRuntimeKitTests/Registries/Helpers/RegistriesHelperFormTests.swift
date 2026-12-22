import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The nine helper forms against the frontend's (`src/panels/config/helpers/forms/ha-*-form.ts`):
/// their fields, what a new helper starts with, what a listed one shows, and what is sent
/// (`src/data/input_*.ts`, `counter.ts`, `timer.ts`, `schedule.ts`).
struct RegistriesHelperFormTests {
    /// The names of a form's fields in order, a section's own after its name.
    private func names(_ fields: [HADashboardFormField]) -> [String] {
        fields.flatMap { [$0.name] + names($0.children) }
    }

    private func field(_ name: String, of domain: HelperDomain) -> HADashboardFormField? {
        func find(_ fields: [HADashboardFormField]) -> HADashboardFormField? {
            for field in fields {
                if field.name == name {
                    return field
                }
                if let child = find(field.children) {
                    return child
                }
            }
            return nil
        }
        return find(RegistriesHelperForm.fields(for: domain))
    }

    private func options(_ name: String, of domain: HelperDomain) -> [String] {
        guard case let .selector(.select(select)) = field(name, of: domain)?.kind else {
            return []
        }
        #expect(select.resolvedMode == .list)
        return select.options.map(\.value)
    }

    // MARK: Fields

    @Test func everyDomainIsAFormHelper() {
        #expect(HelperDomain.allCases.map(\.rawValue) == [
            "input_boolean", "input_button", "input_text", "input_number", "input_datetime", "input_select",
            "counter", "timer", "schedule",
        ])
        #expect(HelperDomain(rawValue: "template") == nil)
    }

    @Test func fieldsAreTheFormsInTheirOrder() {
        let expected: [HelperDomain: [String]] = [
            .inputBoolean: ["name", "icon", "more_options", "initial"],
            .inputButton: ["name", "icon"],
            .inputDatetime: ["name", "icon", "mode"],
            .inputNumber: ["name", "icon", "min", "max", "mode", "step", "device_class", "unit_of_measurement"],
            .inputSelect: ["name", "icon"],
            .inputText: ["name", "icon", "more_options", "min", "max", "mode", "pattern"],
            .counter: ["name", "icon", "minimum", "maximum", "initial", "more_options", "step", "restore"],
            .timer: ["name", "icon", "duration", "restore"],
            .schedule: ["name", "icon"],
        ]
        for domain in HelperDomain.allCases {
            #expect(names(RegistriesHelperForm.fields(for: domain, isNew: false)) == expected[domain], "\(domain)")
        }
    }

    @Test func aNewHelperEndsWithTheAreaPickerButADropdownWhoseOptionsComeFirst() {
        for domain in HelperDomain.allCases {
            let fields = RegistriesHelperForm.fields(for: domain)
            #expect((fields.last?.name == "area") == (domain != .inputSelect), "\(domain)")
            #expect(!names(RegistriesHelperForm.fields(for: domain, isNew: false)).contains("area"))
        }
        #expect(RegistriesHelperForm.area.kind == .selector(.area(HADashboardPlaceSelector())))
    }

    @Test func onlyTheNameIsRequired() {
        for domain in HelperDomain.allCases {
            let fields = RegistriesHelperForm.fields(for: domain)
            #expect(HADashboardFormField.missingRequired(fields, in: [:]) == ["name"], "\(domain)")
            #expect(fields.first?.kind == .selector(.text(HADashboardTextSelector())))
            #expect(fields.dropFirst().first?.kind == .selector(.icon(placeholder: nil)))
        }
    }

    @Test func radiosOfferTheFormsOptions() {
        #expect(options("initial", of: .inputBoolean) == ["restore", "on", "off"])
        #expect(options("mode", of: .inputDatetime) == ["date", "time", "datetime"])
        #expect(options("mode", of: .inputNumber) == ["slider", "box"])
        #expect(options("mode", of: .inputText) == ["text", "password"])
    }

    @Test func numbersAreTypedWithTheFormsBounds() {
        // `type="number" step="any"`.
        let any = HADashboardFormFieldKind.selector(.number(HADashboardNumberSelector(step: nil, mode: .box)))
        #expect(field("min", of: .inputNumber)?.kind == any)
        #expect(field("max", of: .inputNumber)?.kind == any)
        #expect(field("step", of: .inputNumber)?.kind == any)
        // `type="number" min="0" max="255"`.
        let length = HADashboardFormFieldKind.selector(.number(HADashboardNumberSelector(
            minimum: 0,
            maximum: 255,
            step: 1,
            mode: .box
        )))
        #expect(field("min", of: .inputText)?.kind == length)
        #expect(field("max", of: .inputText)?.kind == length)
        let whole = HADashboardFormFieldKind.selector(.number(HADashboardNumberSelector(step: 1, mode: .box)))
        for name in ["minimum", "maximum", "initial", "step"] {
            #expect(field(name, of: .counter)?.kind == whole, "\(name)")
        }
    }

    @Test func theOtherFieldsAreTheFormsPickers() {
        #expect(field("device_class", of: .inputNumber)?.kind == .selector(.deviceClass(
            domain: "number",
            isMultiple: false
        )))
        #expect(field("duration", of: .timer)?.kind == .selector(.duration(HADashboardDurationSelector())))
        // A checkbox for the timer, a switch for the counter.
        #expect(field("restore", of: .timer)?.kind == .boolean)
        #expect(field("restore", of: .counter)?.kind == .selector(.boolean))
        for domain in [HelperDomain.inputBoolean, .inputText, .counter] {
            guard case let .expandable(_, title, _, isExpanded, flatten) = field("more_options", of: domain)?.kind
            else {
                Issue.record("\(domain) has no More options")
                continue
            }
            #expect(title == "More options")
            #expect(!isExpanded)
            #expect(flatten)
        }
    }

    @Test func fieldsAreCalledAsTheFrontendCallsThem() {
        #expect(RegistriesHelperForm.labels(for: .inputBoolean) == [
            "name": "Name", "icon": "Icon", "area": "Area", "initial": "Each time Home Assistant starts",
        ])
        #expect(RegistriesHelperForm.labels(for: .inputDatetime)["mode"] == "What do you want to input")
        let number = RegistriesHelperForm.labels(for: .inputNumber)
        #expect(number["min"] == "Minimum value")
        #expect(number["max"] == "Maximum value")
        #expect(number["mode"] == "Display mode")
        #expect(number["step"] == "Step size")
        #expect(number["device_class"] == "Device class")
        #expect(number["unit_of_measurement"] == "Unit of measurement")
        let text = RegistriesHelperForm.labels(for: .inputText)
        #expect(text["min"] == "Minimum length")
        #expect(text["max"] == "Maximum length")
        #expect(text["pattern"] == "Regex pattern")
        let counter = RegistriesHelperForm.labels(for: .counter)
        #expect(counter["minimum"] == "Minimum value")
        #expect(counter["initial"] == "Initial value")
        #expect(counter["restore"] == "Restore the last known value when Home Assistant starts")
        let timer = RegistriesHelperForm.labels(for: .timer)
        #expect(timer["duration"] == "Duration")
        #expect(timer["restore"] == "Restore state and time when Home Assistant starts")
        #expect(RegistriesHelperForm.helpers(for: .inputBoolean) == [
            "initial": "Changing this does not affect the toggle right now.",
        ])
        #expect(RegistriesHelperForm.helpers(for: .inputText) == ["pattern": "Used for client-side validation"])
        #expect(RegistriesHelperForm.helpers(for: .timer).isEmpty)
        // Every field has a name to show.
        for domain in HelperDomain.allCases {
            let labels = RegistriesHelperForm.labels(for: domain)
            for name in names(RegistriesHelperForm.fields(for: domain)) where name != "more_options" {
                #expect(labels[name] != nil, "\(domain) \(name)")
            }
        }
    }

    // MARK: What a form starts with

    @Test func aNewHelperStartsWithTheFormsDefaults() {
        #expect(RegistriesHelperForm.initialData(for: .inputBoolean) == ["initial": "restore"])
        #expect(RegistriesHelperForm.initialData(for: .inputButton) == [:])
        #expect(RegistriesHelperForm.initialData(for: .inputDatetime) == ["mode": "date"])
        #expect(RegistriesHelperForm.initialData(for: .inputNumber) == [
            "min": 0, "max": 100, "mode": "slider", "step": 1,
        ])
        #expect(RegistriesHelperForm.initialData(for: .inputSelect) == ["options": []])
        #expect(RegistriesHelperForm.initialData(for: .inputText) == ["min": 0, "max": 100, "mode": "text"])
        #expect(RegistriesHelperForm.initialData(for: .counter) == ["initial": 0, "step": 1, "restore": true])
        #expect(RegistriesHelperForm.initialData(for: .timer) == [
            "duration": ["hours": 0, "minutes": 0, "seconds": 0], "restore": false,
        ])
        #expect(RegistriesHelperForm.initialData(for: .schedule) == [
            "sunday": [], "monday": [], "tuesday": [], "wednesday": [], "thursday": [], "friday": [], "saturday": [],
        ])
    }

    @Test func aListedHelperShowsItsValues() {
        func shown(_ item: [String: HADashboardValue], _ domain: HelperDomain) -> [String: HADashboardValue] {
            RegistriesHelperForm.data(of: item, domain: domain)
        }
        #expect(shown(["id": "guest", "name": "Guest", "initial": false], .inputBoolean)
            == ["name": "Guest", "initial": "off"])
        #expect(shown(["name": "Guest", "icon": "mdi:account", "initial": true], .inputBoolean)
            == ["name": "Guest", "icon": "mdi:account", "initial": "on"])
        #expect(shown(["name": "Wake", "has_date": true, "has_time": true], .inputDatetime)
            == ["name": "Wake", "mode": "datetime"])
        #expect(shown(["name": "Wake", "has_date": false, "has_time": true], .inputDatetime)
            == ["name": "Wake", "mode": "time"])
        #expect(shown(
            ["name": "Target", "min": 15, "max": 25, "step": 0.5, "mode": "box", "unit_of_measurement": "°C"],
            .inputNumber
        ) == ["name": "Target", "min": 15, "max": 25, "step": 0.5, "mode": "box", "unit_of_measurement": "°C"])
        #expect(shown(["name": "Mode", "options": ["Home", "Away"]], .inputSelect)
            == ["name": "Mode", "options": ["Home", "Away"]])
        // `item.max || 100`.
        #expect(shown(["name": "Note", "min": 2, "max": 0, "pattern": "a+"], .inputText)
            == ["name": "Note", "min": 2, "max": 100, "mode": "text", "pattern": "a+"])
        #expect(shown(
            ["name": "Coffees", "initial": 3, "step": 2, "restore": false, "minimum": .null, "maximum": 10],
            .counter
        ) == ["name": "Coffees", "initial": 3, "step": 2, "restore": false, "maximum": 10])
        #expect(shown(["name": "Laundry", "duration": "1:30:05", "restore": true], .timer)
            == ["name": "Laundry", "duration": ["hours": 1, "minutes": 30, "seconds": 5], "restore": true])
    }

    @Test func aDurationIsReadAsTheDurationInputReadsIt() {
        #expect(RegistriesHelperForm.duration("0:05:00") == ["hours": 0, "minutes": 5, "seconds": 0])
        #expect(RegistriesHelperForm.duration("00:00:00") == ["hours": 0, "minutes": 0, "seconds": 0])
        #expect(RegistriesHelperForm.duration(90) == ["hours": 0, "minutes": 1, "seconds": 30])
        #expect(RegistriesHelperForm.duration("45") == ["hours": 0, "minutes": 0, "seconds": 45])
        #expect(RegistriesHelperForm.duration(["hours": "1", "minutes": 2]) == [
            "hours": 1, "minutes": 2, "seconds": 0,
        ])
        #expect(RegistriesHelperForm.duration(nil) == ["hours": 0, "minutes": 0, "seconds": 0])
    }
}
