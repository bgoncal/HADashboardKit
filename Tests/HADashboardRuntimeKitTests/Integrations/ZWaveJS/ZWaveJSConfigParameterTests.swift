import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The rules the node configuration page draws and checks a parameter by.
struct ZWaveJSConfigParameterTests {
    static let answer: HADashboardValue = [
        "5-112-0-3": [
            "property": 3, "property_key": .null, "endpoint": 0, "value": 30, "configuration_value_type": "manual_entry",
            "metadata": [
                "description": "Seconds before the light turns off", "label": "Auto off timer", "max": 32767, "min": 0,
                "readable": true, "writeable": true, "type": "number", "unit": "s", "default": 0,
            ],
        ],
        "5-112-0-1": [
            "property": 1, "property_key": .null, "endpoint": 0, "value": 1, "configuration_value_type": "enumerated",
            "metadata": [
                "description": .null, "label": "LED indicator", "max": 1, "min": 0, "readable": true,
                "writeable": true, "type": "number", "unit": .null, "states": ["0": "Disabled", "1": "Enabled"],
                "default": 1,
            ],
        ],
        "5-112-0-2-255": [
            "property": 2, "property_key": 255, "endpoint": 0, "value": 2, "configuration_value_type": "enumerated",
            "metadata": [
                "label": "Paddle mode", "max": 2, "min": 0, "writeable": true, "type": "number",
                "states": ["2": "Inverted", "0": "Normal", "1": "Toggle"], "default": 0,
            ],
        ],
        "5-112-0-2-65280": [
            "property": 2, "property_key": 65280, "endpoint": 0, "value": 7, "configuration_value_type": "enumerated",
            "metadata": [
                "label": "Colour", "max": 7, "min": 0, "writeable": true, "type": "number",
                "states": ["0": "a", "1": "b", "2": "c", "3": "d", "4": "e", "7": "h"], "default": 4,
            ],
        ],
        "5-112-1-9": [
            "property": 9, "property_key": .null, "endpoint": 1, "value": 12, "configuration_value_type": "manual_entry",
            "metadata": [
                "label": "Level", "max": 99, "min": 0, "writeable": true, "type": "number",
                "states": ["0": "Off", "99": "Full"], "default": 99,
            ],
        ],
        "5-112-1-10": [
            "property": 10, "property_key": .null, "endpoint": 1, "value": 4, "configuration_value_type": "range",
            "metadata": ["label": "Firmware", "writeable": false, "type": "number"],
        ],
    ]

    private var groups: [(endpoint: Int, parameters: [ZWaveJSConfigParameter])] {
        ZWaveJSConfigParameter.byEndpoint(from: Self.answer)
    }

    private func parameter(_ id: String) throws -> ZWaveJSConfigParameter {
        try #require(groups.flatMap(\.parameters).first { $0.id == id })
    }

    @Test func parametersAreGroupedByEndpointAndSortedByNumberThenBitmask() {
        #expect(groups.map(\.endpoint) == [0, 1])
        #expect(groups[0].parameters.map(\.id) == ["5-112-0-1", "5-112-0-2-255", "5-112-0-2-65280", "5-112-0-3"])
        #expect(groups[1].parameters.map(\.id) == ["5-112-1-9", "5-112-1-10"])
    }

    @Test func twoStatesNamedDisabledAndEnabledAreASwitch() throws {
        let led = try parameter("5-112-0-1")
        #expect(led.isEnumeratedBoolean)
        #expect(led.control == .toggle)
        #expect(led.defaultText(yes: "Yes", no: "No") == "Yes")
    }

    @Test func aFewNamedValuesAreAMenuAndManyAPicker() throws {
        let paddle = try parameter("5-112-0-2-255")
        #expect(paddle.control == .select(states: [
            .init(value: 0, label: "Normal"), .init(value: 1, label: "Toggle"), .init(value: 2, label: "Inverted"),
        ]))
        #expect(paddle.bitmaskText == "ff")
        #expect(paddle.defaultText(yes: "Yes", no: "No") == "Normal")
        let colour = try parameter("5-112-0-2-65280")
        guard case let .picker(states) = colour.control else {
            Issue.record("Six named values are a picker")
            return
        }
        #expect(states.map(\.value) == [0, 1, 2, 3, 4, 7])
        #expect(colour.bitmaskText == "ff00")
    }

    @Test func aTypedNumberOffersItsNamedValuesWhenTheRangeIsSmall() throws {
        let level = try parameter("5-112-1-9")
        #expect(level.control == .manualEntry(states: [.init(value: 0, label: "Off"), .init(value: 99, label: "Full")]))
        #expect(level.defaultText(yes: "Yes", no: "No") == "99 - Full")
        let timer = try parameter("5-112-0-3")
        #expect(timer.control == .manualEntry(states: []))
        #expect(timer.defaultText(yes: "Yes", no: "No") == "0")
        #expect(timer.unit == "s")
    }

    @Test func anythingElseIsOnlyShown() throws {
        let firmware = try parameter("5-112-1-10")
        #expect(firmware.control == .text)
        #expect(!firmware.isWriteable)
        #expect(firmware.defaultText(yes: "Yes", no: "No") == nil)
    }

    @Test func aTypedNumberIsChecked() throws {
        let timer = try parameter("5-112-0-3")
        #expect(timer.entry("") == .notNumeric)
        #expect(timer.entry("abc") == .notNumeric)
        #expect(timer.entry("30") == .unchanged)
        #expect(timer.entry("-1") == .notInRange(min: 0, max: 32767))
        #expect(timer.entry("40000") == .notInRange(min: 0, max: 32767))
        #expect(timer.entry(" 45 ") == .value(45))
    }

    @Test func aParameterIsSetOnItsEndpointWithItsBitmask() throws {
        let timer = try parameter("5-112-0-3")
        #expect(timer.setRequest(deviceId: "d1", value: 45) == .setConfigParameter(
            deviceId: "d1",
            property: 3,
            endpoint: 0,
            value: 45,
            propertyKey: nil
        ))
        let paddle = try parameter("5-112-0-2-255")
        #expect(paddle.setRequest(deviceId: "d1", value: 1) == .setConfigParameter(
            deviceId: "d1",
            property: 2,
            endpoint: 0,
            value: 1,
            propertyKey: 255
        ))
        let level = try parameter("5-112-1-9")
        #expect(level.setRequest(deviceId: "d1", value: 50).message.data["endpoint"] == 1)
    }
}
