import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// How a form's schema, as a data entry flow's step writes it, is read, filled in and checked.
struct FormSchemaTests {
    /// The schema of the MQTT broker step, cut down, with a section.
    private let schema: HADashboardValue = [
        ["name": "broker", "type": "string", "required": true],
        ["name": "port", "type": "integer", "required": true, "default": 1883, "valueMin": 1, "valueMax": 65535],
        ["name": "username", "type": "string", "description": ["suggested_value": "mqtt"]],
        ["name": "password", "type": "string", "format": "password"],
        ["name": "discovery", "type": "boolean", "required": true],
        ["name": "protocol", "type": "select", "options": [["3.1", "3.1"], ["5", "5"]], "required": true],
        ["name": "advanced", "type": "expandable", "required": true, "schema": [
            ["name": "client_id", "type": "string"],
            ["name": "keepalive", "required": true, "selector": ["number": ["min": 15, "mode": "box"]]],
        ]],
        [
            "name": "certificate",
            "selector": ["select": ["options": ["auto", "custom"]]],
            "visible": ["field": "discovery", "value": true],
        ],
        ["name": "later", "type": "made_up"],
        "not a field",
    ]

    @Test func everyFieldIsReadWithItsKind() {
        let fields = HADashboardFormField.fields(schema)
        #expect(fields.map(\.name) == [
            "broker", "port", "username", "password", "discovery", "protocol", "advanced", "certificate", "later",
        ])
        #expect(fields[0].kind == .string(format: nil, autocomplete: nil))
        #expect(fields[1].kind == .integer(minimum: 1, maximum: 65535))
        #expect(fields[3].kind == .string(format: "password", autocomplete: nil))
        #expect(fields[5].kind == .select(options: [
            HADashboardSelectOption(value: "3.1", label: "3.1"),
            HADashboardSelectOption(value: "5", label: "5"),
        ]))
        #expect(fields[6].children.map(\.name) == ["client_id", "keepalive"])
        #expect(!fields[6].isFlattened)
        #expect(fields[8].kind == .unknown(type: "made_up"))
    }

    @Test func aFormStartsAsTheFrontendStartsIt() {
        let data = HADashboardFormField.initialData(for: HADashboardFormField.fields(schema))
        #expect(data == [
            "broker": "",
            "port": 1883,
            "username": "mqtt",
            "discovery": false,
            "protocol": "3.1",
            "advanced": ["keepalive": 15],
        ])
    }

    @Test func requiredFieldsWithNoValueAreMissingSectionsAmongThem() {
        let fields = HADashboardFormField.fields(schema)
        var data = HADashboardFormField.initialData(for: fields)
        #expect(HADashboardFormField.missingRequired(fields, in: data) == ["broker"])
        data["broker"] = "core-mosquitto"
        data["advanced"] = [:]
        #expect(HADashboardFormField.missingRequired(fields, in: data) == ["keepalive"])
    }

    @Test func aFieldShowsWhenItsConditionsHold() {
        let visible: HADashboardValue = ["field": "discovery", "value": true]
        #expect(HADashboardFormVisibility.isVisible(nil, data: [:]))
        #expect(!HADashboardFormVisibility.isVisible(false, data: [:]))
        #expect(HADashboardFormVisibility.isVisible(visible, data: ["discovery": true]))
        #expect(!HADashboardFormVisibility.isVisible(visible, data: ["discovery": false]))
        let combined: HADashboardValue = [
            ["condition": "or", "conditions": [
                ["field": "mode", "operator": "in", "value": ["a", "b"]],
                ["field": "name", "operator": "exists"],
            ]],
            ["condition": "not", "conditions": [["field": "mode", "operator": "eq", "value": "b"]]],
        ]
        #expect(HADashboardFormVisibility.isVisible(combined, data: ["mode": "a"]))
        #expect(!HADashboardFormVisibility.isVisible(combined, data: ["mode": "b"]))
        #expect(HADashboardFormVisibility.isVisible(combined, data: ["name": "x"]))
        #expect(!HADashboardFormVisibility.isVisible(combined, data: ["name": ""]))
        #expect(!HADashboardFormVisibility.isVisible(["field": "x", "operator": "later"], data: [:]))
    }
}
