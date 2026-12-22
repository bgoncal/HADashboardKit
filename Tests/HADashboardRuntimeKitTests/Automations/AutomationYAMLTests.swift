import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the editors write as YAML reads back as the same value.
struct AutomationYAMLTests {
    private func roundTrip(_ value: HADashboardValue, sourceLocation: SourceLocation = #_sourceLocation) {
        let text = AutomationYAML.string(from: value)
        #expect(AutomationYAML.value(from: text) == value, "\(text)", sourceLocation: sourceLocation)
    }

    @Test func aConfigurationIsWrittenInBlockStyleWithItsUsualKeysFirst() {
        let config: HADashboardValue = [
            "mode": "single",
            "actions": [[
                "data": ["brightness_pct": 60],
                "action": "light.turn_on",
                "target": ["entity_id": "light.a"],
            ]],
            "alias": "Morning",
            "triggers": [["at": "06:30:00", "trigger": "time"]],
            "id": "17",
        ]
        #expect(AutomationYAML.string(from: config) == """
        id: "17"
        alias: Morning
        triggers:
          - trigger: time
            at: "06:30:00"
        actions:
          - action: light.turn_on
            target:
              entity_id: light.a
            data:
              brightness_pct: 60
        mode: single
        """)
        roundTrip(config)
    }

    @Test func stringsYAMLWouldReadAsSomethingElseAreQuoted() {
        for text in [
            "on",
            "off",
            "yes",
            "No",
            "true",
            "null",
            "~",
            "12",
            "1.5",
            "00:05:00",
            "-1",
            "",
            " a",
            "a ",
            "{{ states('sensor.a') }}",
            "a: b",
            "a #b",
            "- a",
            "[a]",
            "*",
            "@home",
            "key:",
            "2026-12-22",
            "it's",
            "say \"hi\"",
            "tab\there",
            "back\\slash",
            "é",
            "light.kitchen",
            "/15",
        ] {
            roundTrip(["value": .string(text), "list": [.string(text)]])
        }
    }

    @Test func aTextOfSeveralLinesIsWrittenAsABlock() {
        let template = "{% if is_state('light.a', 'on') %}\n  on\n{% endif %}"
        #expect(AutomationYAML.string(from: ["value_template": .string(template)]) == """
        value_template: |-
          {% if is_state('light.a', 'on') %}
            on
          {% endif %}
        """)
        roundTrip(["value_template": .string(template)])
        roundTrip(["value_template": .string(template + "\n")])
        roundTrip(["a": "line \nwith trailing space"])
        roundTrip(["a": " leading\nspace"])
        roundTrip(["a": "blank\n\nline"])
        roundTrip([["a": "x\ny"], [["nested\ntext"]]])
    }

    @Test func everyKindOfValueIsWritten() {
        roundTrip([
            "null": .null, "bool": true, "int": 5, "negative": -3, "float": 2.5, "empty_list": [],
            "empty_map": .object([:]), "list": [1, "two", [3, 4], ["five": 5], [], .object([:])],
            "map": ["a": ["b": ["c": "d"]]], "weird key": 1, "on": "quoted key",
        ])
        roundTrip([1, 2, 3])
        roundTrip("just text")
        roundTrip(42)
        #expect(AutomationYAML.string(from: .object([:])) == "{}")
        #expect(AutomationYAML.string(from: []) == "[]")
    }

    @Test func whatIsNotYAMLReadsAsNothing() {
        #expect(AutomationYAML.value(from: "a: [1, 2") == nil)
        #expect(AutomationYAML.value(from: "a:\n  - b\n c") == nil)
        #expect(AutomationYAML.value(from: "{\"a\": 1}") == ["a": 1])
        #expect(AutomationYAML.value(from: "") == .null)
    }
}
