import Foundation
import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

/// How the fields of a card's form write what the user picks, and read it again.
struct DashboardFieldValueTests {
    // MARK: Words

    @Test func wordsAreLookedUpByTheirWholeKeyFirst() {
        let words = DashboardFrontendWords { key in
            key == "ui.panel.lovelace.editor.card.tile.name" ? "Tegel" : nil
        }
        #expect(words.text("card.tile.name") == "Tegel")
        #expect(words.text("card.button.name") == "Button")
        #expect(words.text("ui.common.add") == "Add")
        #expect(words.optional("card.tile.no_such_words") == nil)
        #expect(words.text("card.tile.no_such_words") == "No such words")
    }

    @Test func wordsAreFilledIn() {
        let text = DashboardFrontendWords.english.text(
            "ui.errors.config.key_wrong_type",
            ["key": "entity", "type_correct": "a", "type_wrong": "b"]
        )
        #expect(text.contains("entity"))
        #expect(!text.contains("{key}"))
    }

    // MARK: Pieces of a line

    @Test(arguments: [
        #"[{"type": "name", "name": "device"}, {"type": "text", "text": "-"}, {"type": "state"}]"#,
        #"[{"type": "hologram", "depth": 2}]"#,
    ])
    func contentIsWrittenAsItWasRead(_ json: String) throws {
        let value = try value(json)
        #expect(DashboardContentNotation.content.value(DashboardContentNotation.content.items(value)) == value)
    }

    @Test(arguments: [#""Lamp""#, #"{"type": "device"}"#, #"[{"type": "area"}, {"type": "text", "text": "x"}]"#])
    func aNameIsWrittenAsItWasRead(_ json: String) throws {
        let value = try value(json)
        #expect(DashboardContentNotation.name.value(DashboardContentNotation.name.items(value)) == value)
    }

    @Test(arguments: [#""state""#, #"["state", "last_changed"]"#, #"["brightness", "parent_device_name"]"#])
    func stateContentIsWrittenAsItWasRead(_ json: String) throws {
        let value = try value(json)
        let notation = DashboardContentNotation.words
        #expect(notation.value(notation.items(value)) == value)
        #expect(notation.items(value).compactMap { notation.item(notation.part($0)) } == notation.items(value))
    }

    private func value(_ json: String) throws -> HADashboardValue {
        try #require(HADashboardValue(any: JSONSerialization.jsonObject(
            with: Data(json.utf8),
            options: .fragmentsAllowed
        )))
    }

    // MARK: Periods, colors and actions

    @Test func aPeriodIsReadFromWhatItIsWrittenAs() {
        for period in DashboardPeriodName.allCases where period != .unknown {
            #expect(DashboardPeriodName(value: period.value) == period)
        }
        #expect(DashboardPeriodName(value: ["rolling_window": ["duration": 3]]) == .unknown)
    }

    @Test func theVocabulariesAreTheFrontends() {
        #expect(DashboardColorName.allCases.count == 26)
        #expect(DashboardColorName(rawValue: "deep-orange") == .deepOrange)
        #expect(DashboardColorName(rawValue: "mauve") == nil)
        #expect(HADashboardActionType.offered.map(\.rawValue) == [
            "more-info", "toggle", "navigate", "url", "perform-action", "assist", "none",
        ])
        #expect(HADashboardActionType(rawValue: "explode") == nil)
        #expect(HADashboardEntityNameType.allCases.filter { $0 != .unknown }.map(\.rawValue).contains("parent_device"))
        #expect(HADashboardEntityContentKind.allCases.filter { $0 != .unknown }.map(\.rawValue)
            == ["name", "state", "attribute", "text"])
    }

    // MARK: States

    @Test func aDomainsStatesComeInTheFrontendsOrder() {
        #expect(DashboardEntityStates.states(ofDomain: "binary_sensor") == ["unavailable", "unknown", "on", "off"])
        #expect(DashboardEntityStates.states(ofDomain: "person", zones: ["Work"]).last == "Work")
        #expect(DashboardEntityStates.states(ofDomain: "sensor") == DashboardEntityStates.common)
    }

    @Test func anEntityAddsTheStatesItLists() throws {
        let climate = try #require(Fixtures.entity("climate.hall", "heat", [
            "hvac_modes": ["off", "vacation", "heat", "cool"], "fan_modes": ["low", "high"],
        ]))
        #expect(DashboardEntityStates.states(of: climate) == [
            "unavailable", "unknown", "heat", "vacation", "cool", "off",
        ])
        #expect(DashboardEntityStates.states(of: climate, attribute: "fan_mode") == ["low", "high"])
    }

    // MARK: Dates of a clock

    @Test func aDateFormatBecomesItsParts() {
        let english = Locale(identifier: "en_US")
        #expect(DashboardClockDateParts.parts(of: "short", locale: english) == [
            .monthNumeric, .separatorSlash, .dayNumeric, .separatorSlash, .year2Digit,
        ])
        #expect(DashboardClockDateParts.parts(of: "full", locale: english) == [
            .weekdayLong, .separatorComma, .monthLong, .dayNumeric, .separatorComma, .yearNumeric,
        ])
        #expect(DashboardClockDateParts.parts(ofPattern: "d 'de' MMMM 'de' y") == [
            .dayNumeric, .monthLong, .yearNumeric,
        ])
        #expect(DashboardClockDateParts.parts(of: "iso", locale: english) == [
            .yearNumeric, .separatorDash, .month2Digit, .separatorDash, .day2Digit,
        ])
    }

    // MARK: Fields

    @Test func aFieldKeepsItsContextAndWhetherItIsFlattened() throws {
        let fields = HADashboardFormField.fields([
            ["name": "", "type": "grid", "schema": [["name": "icon", "selector": ["icon": [:]],
                                                     "context": ["icon_entity": "entity"]]]],
            ["name": "limits", "type": "grid", "schema": [["name": "min", "selector": ["number": [:]]]]],
            ["name": "", "type": "optional_actions", "flatten": true, "schema": [
                ["name": "hold_action", "selector": ["ui_action": ["default_action": "none"]]],
            ]],
        ])
        #expect(fields.map(\.isFlattened) == [true, false, true])
        #expect(try #require(fields.first?.children.first).context == ["icon_entity": "entity"])
    }
}
