import Foundation
import HADashboardKit
import Testing

/// A configuration that is edited is written back whole, so nothing of it may be lost in the reading.
struct PreservingValueTests {
    @Test func keysWhoseValueIsNullAreKept() throws {
        let json = Data(#"{"a": null, "b": [null, {"c": null}], "d": true, "e": 1, "f": 1.5, "g": "x"}"#.utf8)
        let object = try JSONSerialization.jsonObject(with: json)
        let expected = HADashboardValue.object([
            "a": .null,
            "b": .array([.null, .object(["c": .null])]),
            "d": .bool(true),
            "e": .number(1),
            "f": .number(1.5),
            "g": .string("x"),
        ])
        #expect(HADashboardValue(preserving: object) == expected)
        #expect(HADashboardValue(preserving: HADashboardValue(preserving: object).anyValue) == expected)
    }

    @Test func yamlKeepsThemToo() throws {
        let value = try HADashboardValue(preservingYAML: "type: custom:thing\nicon:\ncards:\n  - null\n")
        #expect(value == .object(["type": .string("custom:thing"), "icon": .null, "cards": .array([.null])]))
        #expect(throws: HADashboardParserError.self) { try HADashboardValue(preservingYAML: "a: [") }
    }
}
