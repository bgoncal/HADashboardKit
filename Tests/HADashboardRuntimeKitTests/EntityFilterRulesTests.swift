@testable import HADashboardRuntimeKit
import Testing

/// Which entities an `entity-filter` card lets through, as `hui-entity-filter-card` and
/// `evaluateStateFilter` decide.
struct EntityFilterRulesTests {
    private static let states = ["light.a": "on", "light.b": "off", "sensor.t": "21.5", "sensor.u": "9"]
    private static let attributes = ["light.a": "255", "light.b": "10"]

    private let context = HADashboardConditionContext(
        state: { states[$0] },
        attribute: { entityId, attribute in attribute == "brightness" ? attributes[entityId] : nil }
    )

    private func passing(_ yaml: String) throws -> [String] {
        let card = try HADashboardParser.card(yaml: yaml)
        guard case let .entityFilter(filter) = card.content else {
            Issue.record("not an entity filter")
            return []
        }
        return EntityFilterRules.passing(filter, rawEntities: card.raw["entities"]?.arrayValue ?? [], context: context)
            .compactMap { $0.stringValue ?? $0["entity"]?.stringValue }
    }

    @Test func aStateFilterLetsThroughTheEntitiesInAState() throws {
        try #expect(passing("""
        type: entity-filter
        entities: [light.a, light.b, light.missing]
        state_filter: ["on"]
        """) == ["light.a"])
    }

    @Test func conditionsAreAboutEachEntity() throws {
        try #expect(passing("""
        type: entity-filter
        entities: [sensor.t, sensor.u]
        conditions:
          - condition: numeric_state
            above: 10
        """) == ["sensor.t"])
    }

    @Test func anEntitysOwnFilterWinsOverTheCards() throws {
        try #expect(passing("""
        type: entity-filter
        entities:
          - light.a
          - entity: light.b
            state_filter: ["off"]
        state_filter: ["on"]
        """) == ["light.a", "light.b"])
    }

    @Test func numbersCompareAsNumbersAndAttributesCanBeCompared() throws {
        try #expect(passing("""
        type: entity-filter
        entities: [sensor.t, sensor.u]
        state_filter:
          - operator: ">"
            value: 10
        """) == ["sensor.t"])
        try #expect(passing("""
        type: entity-filter
        entities: [light.a, light.b]
        state_filter:
          - operator: ">="
            attribute: brightness
            value: 100
        """) == ["light.a"])
    }

    @Test(arguments: [
        ("==", ["21.50"], "21.5", true), ("!=", ["on"], "off", true), ("<", ["10"], "9", true),
        ("<=", ["9"], "9", true), ("in", ["on", "off"], "off", true), ("not in", ["on"], "on", false),
        ("regex", ["^of+$"], "off", true), ("regex", ["("], "off", false), ("~", ["on"], "on", false),
    ])
    func eachComparison(comparison: String, values: [String], value: String, passes: Bool) {
        let card = HADashboardParser.card(from: [
            "type": "entity-filter",
            "entities": ["light.a"],
            "state_filter": [["operator": .string(comparison), "value": .array(values.map(HADashboardValue.string))]],
        ])
        guard case let .entityFilter(filter) = card.content, let stateFilter = filter.stateFilter?.first else {
            Issue.record("no filter")
            return
        }
        #expect(EntityFilterRules.passes(stateFilter, value: value) == passes)
    }
}
