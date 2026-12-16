import Foundation
import HADashboardKit
import Testing

/// The value tree YAML and JSON are read into, and how a configuration reads it.
struct ValueTests {
    @Test func yamlScalarsBecomeTheirKinds() throws {
        let value = try HADashboardValue(yaml: """
        text: hello
        quoted: "5"
        number: 5
        decimal: 2.5
        yes: true
        nothing: null
        list: [a, 1]
        """)
        #expect(value["text"] == .string("hello"))
        #expect(value["quoted"] == .string("5"))
        #expect(value["number"] == .number(5))
        #expect(value["decimal"] == .number(2.5))
        #expect(value["yes"] == .bool(true))
        // A null reads as a missing key, which is how a configuration treats it.
        #expect(value["nothing"] == nil)
        #expect(value["list"] == .array([.string("a"), .number(1)]))
        #expect(value["missing"] == nil)
    }

    @Test func aNumberReadsAsTextWhereTextIsMeant() {
        // YAML turns an unquoted 5 into a number where a configuration means the state "5".
        #expect(HADashboardValue.number(5).stringValue == "5")
        #expect(HADashboardValue.number(2.5).stringValue == "2.5")
        #expect(HADashboardValue.string("on").stringValue == "on")
        #expect(HADashboardValue.bool(true).stringValue == nil)
    }

    @Test func textThatHoldsANumberReadsAsOne() {
        #expect(HADashboardValue.string("20").doubleValue == 20)
        #expect(HADashboardValue.string("20").intValue == 20)
        #expect(HADashboardValue.number(2.5).intValue == nil)
        #expect(HADashboardValue.string("warm").doubleValue == nil)
        #expect(HADashboardValue.bool(true).boolValue == true)
        #expect(HADashboardValue.string("true").boolValue == nil)
    }

    @Test func oneStringIsAListOfOne() {
        #expect(HADashboardValue.string("on").stringArrayValue == ["on"])
        #expect(HADashboardValue.array(["on", 5]).stringArrayValue == ["on", "5"])
        #expect(HADashboardValue.bool(true).stringArrayValue == nil)
    }

    @Test func subscriptingSomethingThatIsNotAMappingIsNil() {
        #expect(HADashboardValue.string("x")["key"] == nil)
        #expect(HADashboardValue.array([])["key"] == nil)
    }

    @Test func mergingSetsValuesOverAnObjectsOwnAndLeavesNullsOut() {
        let base: HADashboardValue = ["a": 1, "b": 2]
        let merged = base.merging(["b": 3, "c": 4, "a": .null])
        #expect(merged == ["b": 3, "c": 4])
    }

    @Test func foundationValuesGoInAndOut() {
        let value = HADashboardValue(any: ["name": "Lamp", "level": 3, "on": true, "tags": ["a", "b"]] as [String: Any])
        #expect(value["name"] == .string("Lamp"))
        #expect(value["level"] == .number(3))
        #expect(value["on"] == .bool(true))
        #expect(value["tags"] == .array(["a", "b"]))
        let back = value.anyValue as? [String: Any]
        #expect(back?["name"] as? String == "Lamp")
        #expect(back?["on"] as? Bool == true)
        #expect(JSONSerialization.isValidJSONObject(value.anyValue))
    }

    @Test func jsonKeepsBooleansAndNumbersApart() throws {
        let value = try HADashboardValue(json: Data(#"{"flag": true, "count": 1, "zero": 0, "off": false}"#.utf8))
        #expect(value["flag"] == .bool(true))
        #expect(value["off"] == .bool(false))
        #expect(value["count"] == .number(1))
        #expect(value["zero"] == .number(0))
    }
}
