import HADashboardKit
import Testing

/// Visibility conditions hold when the frontend's would: a port of its `checkConditionsMet`.
struct ConditionTests {
    private let context = conditionContext(
        states: ["light.ceiling": "on", "sensor.temperature": "21.5", "input_select.mode": "on"],
        attributes: ["light.ceiling": ["brightness": "128"]],
        viewColumns: 2,
        screenWidth: 800,
        userId: "user-1"
    )

    // MARK: - State

    @Test func aStateConditionComparesTheEntitysState() throws {
        #expect(try condition(yaml: "condition: state\nentity: light.ceiling\nstate: 'on'").isMet(in: context))
        #expect(try !condition(yaml: "condition: state\nentity: light.ceiling\nstate: 'off'").isMet(in: context))
        #expect(try condition(yaml: "condition: state\nentity: light.ceiling\nstate: ['off', 'on']").isMet(in: context))
        #expect(try condition(yaml: "condition: state\nentity: light.ceiling\nstate_not: 'off'").isMet(in: context))
        #expect(try !condition(yaml: "condition: state\nentity: light.ceiling\nstate_not: 'on'").isMet(in: context))
    }

    @Test func aConditionWithoutAKindIsAStateCondition() throws {
        #expect(try condition(yaml: "entity: light.ceiling\nstate: 'on'").isMet(in: context))
    }

    @Test func aStateConditionCanCompareAnAttribute() throws {
        let yaml = "condition: state\nentity: light.ceiling\nattribute: brightness\nstate: '128'"
        #expect(try condition(yaml: yaml).isMet(in: context))
    }

    @Test func aMissingEntityReadsAsUnknown() throws {
        #expect(try condition(yaml: "condition: state\nentity: light.gone\nstate: unknown").isMet(in: context))
        #expect(try !condition(yaml: "condition: state\nentity: light.gone\nstate: 'on'").isMet(in: context))
    }

    @Test func aValueThatNamesAnEntityComparesWithItsState() throws {
        // `input_select.mode` is "on", and so is the light.
        let yaml = "condition: state\nentity: light.ceiling\nstate: input_select.mode"
        #expect(try condition(yaml: yaml).isMet(in: context))
    }

    @Test func aStateConditionWithNothingToCompareNeverHolds() throws {
        #expect(try !condition(yaml: "condition: state\nentity: light.ceiling").isMet(in: context))
    }

    @Test func aConditionWithoutAnEntityIsAboutTheCardsOwn() throws {
        let own = conditionContext(states: ["light.ceiling": "on"], entityId: "light.ceiling")
        #expect(try condition(yaml: "condition: state\nstate: 'on'").isMet(in: own))
    }

    // MARK: - Numeric state

    @Test func aNumericStateConditionComparesNumbers() throws {
        func met(_ bounds: String) throws -> Bool {
            try condition(yaml: "condition: numeric_state\nentity: sensor.temperature\n\(bounds)").isMet(in: context)
        }
        #expect(try met("above: 20"))
        #expect(try !met("above: 21.5"))
        #expect(try met("below: 22"))
        #expect(try met("above: 20\nbelow: 22"))
        #expect(try !met("above: 22"))
        // Bounds written as text are numbers too.
        #expect(try met("above: '20'"))
    }

    @Test func aNumericStateConditionOnSomethingThatIsNotANumberNeverHolds() throws {
        #expect(try !condition(yaml: "condition: numeric_state\nentity: light.ceiling\nabove: 0").isMet(in: context))
        #expect(try !condition(yaml: "condition: numeric_state\nentity: light.gone\nabove: 0").isMet(in: context))
    }

    // MARK: - Screen, columns, user

    @Test func aScreenConditionMatchesAWidthRange() throws {
        func met(_ query: String, width: Double?) throws -> Bool {
            try condition(yaml: "condition: screen\nmedia_query: '\(query)'")
                .isMet(in: conditionContext(screenWidth: width))
        }
        #expect(try met("(min-width: 768px)", width: 800))
        #expect(try !met("(min-width: 768px)", width: 390))
        #expect(try met("(max-width: 767px)", width: 390))
        #expect(try met("(min-width: 768px) and (max-width: 1023px)", width: 800))
        #expect(try !met("(min-width: 768px) and (max-width: 1023px)", width: 1200))
        // A query that is not a width range is not understood, and does not match.
        #expect(try !met("(orientation: landscape)", width: 800))
        // Nothing to compare with.
        #expect(try !met("(min-width: 768px)", width: nil))
    }

    @Test func aViewColumnsConditionComparesTheColumnsThereIsRoomFor() throws {
        func met(_ bounds: String, columns: Int?) throws -> Bool {
            try condition(yaml: "condition: view_columns\n\(bounds)").isMet(in: conditionContext(viewColumns: columns))
        }
        #expect(try met("min: 2", columns: 2))
        #expect(try !met("min: 3", columns: 2))
        #expect(try met("max: 1", columns: 1))
        #expect(try !met("max: 1", columns: 2))
        // Not laid out yet: every such condition passes, as in the frontend.
        #expect(try met("min: 3", columns: nil))
    }

    @Test func aUserConditionNamesWhoMaySee() throws {
        #expect(try condition(yaml: "condition: user\nusers: [user-1, user-2]").isMet(in: context))
        #expect(try !condition(yaml: "condition: user\nusers: [user-2]").isMet(in: context))
        #expect(try !condition(yaml: "condition: user\nusers: [user-1]").isMet(in: conditionContext()))
    }

    // MARK: - And, or, not

    private static let on = "{condition: state, entity: light.ceiling, state: 'on'}"
    private static let off = "{condition: state, entity: light.ceiling, state: 'off'}"

    @Test func andHoldsWhenEveryConditionDoes() throws {
        #expect(try condition(yaml: "condition: and\nconditions: [\(Self.on), \(Self.on)]").isMet(in: context))
        #expect(try !condition(yaml: "condition: and\nconditions: [\(Self.on), \(Self.off)]").isMet(in: context))
        #expect(try condition(yaml: "condition: and\nconditions: []").isMet(in: context))
    }

    @Test func orHoldsWhenAnyConditionDoes() throws {
        #expect(try condition(yaml: "condition: or\nconditions: [\(Self.off), \(Self.on)]").isMet(in: context))
        #expect(try !condition(yaml: "condition: or\nconditions: [\(Self.off), \(Self.off)]").isMet(in: context))
        // What the editor leaves until a first condition is added: nothing to hold.
        #expect(try !condition(yaml: "condition: or\nconditions: []").isMet(in: context))
    }

    @Test func notHoldsUnlessEveryConditionDoes() throws {
        #expect(try condition(yaml: "condition: not\nconditions: [\(Self.off)]").isMet(in: context))
        #expect(try !condition(yaml: "condition: not\nconditions: [\(Self.on)]").isMet(in: context))
        // The frontend negates the list as a whole: one of them failing is enough.
        #expect(try condition(yaml: "condition: not\nconditions: [\(Self.on), \(Self.off)]").isMet(in: context))
        #expect(try !condition(yaml: "condition: not\nconditions: [\(Self.on), \(Self.on)]").isMet(in: context))
    }

    // MARK: - Lists and unknown

    @Test func aVisibilityListHoldsWhenEveryConditionDoesAndAnEmptyOneAlways() throws {
        let card = try HADashboardParser.card(yaml: """
        type: tile
        entity: light.ceiling
        visibility:
          - condition: state
            entity: light.ceiling
            state: "on"
          - condition: user
            users: [user-1]
        """)
        #expect(card.visibility.areMet(in: context))
        #expect(!card.visibility.areMet(in: conditionContext(states: ["light.ceiling": "on"], userId: "someone")))
        #expect([HADashboardCondition]().areMet(in: context))
    }

    @Test func aConditionWithNoModelNeverHolds() throws {
        let unknown = try condition(yaml: "condition: sun\nafter: sunset")
        #expect(unknown == .unknown("sun", configuration: ["condition": "sun", "after": "sunset"]))
        #expect(!unknown.isMet(in: context))
    }
}
