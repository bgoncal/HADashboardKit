import HADashboardKit
import Testing

/// Every card type with a model is read into its own case.
struct CardTypesTests {
    /// A configuration with everything any of the modelled cards cannot do without.
    private static func configuration(type: String) -> HADashboardValue {
        [
            "type": .string(type),
            "entity": "light.ceiling",
            "area": "kitchen",
            "summary": "light",
            "image": "/local/picture.png",
            "entities": ["light.ceiling", "light.lamp"],
            "cards": [["type": "heading"]],
            "card": ["type": "heading"],
            "conditions": [],
        ]
    }

    @Test(arguments: [
        ("heading", "heading"), ("tile", "tile"), ("area", "area"), ("home-summary", "homeSummary"),
        ("shortcut", "shortcut"), ("repairs", "repairs"), ("updates", "updates"),
        ("discovered-devices", "discoveredDevices"), ("markdown", "markdown"), ("empty-state", "emptyState"),
        ("conditional", "conditional"), ("picture-entity", "pictureEntity"), ("media-control", "mediaControl"),
        ("entities", "entities"), ("vertical-stack", "verticalStack"), ("horizontal-stack", "horizontalStack"),
        ("grid", "grid"), ("button", "button"), ("entity", "entity"), ("glance", "glance"), ("gauge", "gauge"),
        ("light", "light"), ("thermostat", "thermostat"), ("sensor", "sensor"),
        ("weather-forecast", "weatherForecast"), ("clock", "clock"), ("picture", "picture"),
        ("toggle-group", "toggleGroup"), ("alert", "alert"), ("logbook", "logbook"), ("starting", "starting"),
        ("recovery-mode", "recoveryMode"),
    ])
    func aModelledTypeIsReadIntoItsCase(type: String, expectedCase: String) {
        let card = HADashboardParser.card(from: Self.configuration(type: type))
        #expect(caseName(card.content) == expectedCase)
        #expect(card.type == type)
        #expect(card.unknownTypes.isEmpty)
    }

    @Test func aTileReadsItsOptions() throws {
        let card = try HADashboardParser.card(yaml: """
        type: tile
        entity: light.ceiling
        icon: mdi:lamp
        color: amber
        vertical: true
        show_entity_picture: true
        features_position: inline
        features:
          - type: light-brightness
        tap_action:
          action: toggle
        icon_tap_action:
          action: more-info
        """)
        guard case let .tile(tile) = card.content else {
            Issue.record("not a tile")
            return
        }
        #expect(tile.entity == "light.ceiling")
        #expect(tile.icon == "mdi:lamp")
        #expect(tile.color == "amber")
        #expect(tile.isVertical)
        #expect(tile.showsEntityPicture)
        #expect(tile.featuresPosition == .inline)
        #expect(tile.features.map(\.kind) == [.lightBrightness])
        #expect(tile.tapAction == .toggle)
        #expect(tile.iconTapAction == .moreInfo(entityId: nil))
    }

    @Test func aConditionalCardHoldsItsCardAndConditions() throws {
        let card = try HADashboardParser.card(yaml: """
        type: conditional
        conditions:
          - condition: state
            entity: light.ceiling
            state: "on"
        card:
          type: tile
          entity: light.ceiling
        """)
        guard case let .conditional(conditional) = card.content else {
            Issue.record("not a conditional card")
            return
        }
        #expect(conditional.conditions == [.state(
            entity: "light.ceiling",
            attribute: nil,
            state: ["on"],
            stateNot: nil
        )])
        #expect(conditional.card.type == "tile")
    }

    @Test func aStackHoldsItsCardsInOrder() throws {
        let card = try HADashboardParser.card(yaml: """
        type: horizontal-stack
        cards:
          - type: heading
          - type: custom:x
          - type: tile
            entity: light.ceiling
        """)
        guard case let .horizontalStack(stack) = card.content else {
            Issue.record("not a stack")
            return
        }
        #expect(stack.cards.map(\.type) == ["heading", "custom:x", "tile"])
    }

    @Test(arguments: [
        ("light-brightness", "lightBrightness"), ("cover-open-close", "coverOpenClose"),
        ("target-temperature", "targetTemperature"), ("fan-speed", "fanSpeed"), ("alarm-modes", "alarmModes"),
        ("lock-commands", "lockCommands"), ("toggle", "toggle"), ("trend-graph", "trendGraph"),
    ])
    func aModelledFeatureIsReadIntoItsCase(type: String, expectedCase: String) {
        #expect(caseName(HADashboardCardFeature(type: type).kind) == expectedCase)
    }
}
