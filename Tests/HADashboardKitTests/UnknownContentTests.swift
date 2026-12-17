import HADashboardKit
import Testing

/// What the parser has no model for is kept where it was, with its type and what was written.
struct UnknownContentTests {
    @Test func aCardTypeWithNoModelKeepsItsPlaceTypeAndConfiguration() throws {
        let dashboard = try HADashboardParser.dashboard(yaml: """
        views:
          - cards:
              - type: heading
                heading: Before
              - type: custom:mushroom-light-card
                entity: light.lamp
                fancy: true
              - type: heading
                heading: After
        """)
        let cards = dashboard.views[0].cards
        #expect(cards.map(\.type) == ["heading", "custom:mushroom-light-card", "heading"])
        #expect(cards[1].content == .unknown)
        #expect(cards[1].raw["fancy"]?.boolValue == true)
        #expect(cards[1].entityId == "light.lamp")
    }

    @Test(arguments: ["tile", "area", "entity", "gauge", "light", "thermostat", "sensor", "conditional"])
    func aKnownCardMissingWhatItNeedsIsUnknownNotDropped(type: String) {
        let card = HADashboardParser.card(from: ["type": .string(type)])
        #expect(card.content == .unknown)
        #expect(card.type == type)
    }

    @Test func aCardWithNoTypeIsUnknown() {
        let card = HADashboardParser.card(from: ["entity": "light.ceiling"])
        #expect(card.content == .unknown)
        #expect(card.type.isEmpty)
    }

    @Test func anUnknownFeatureIsKeptWithItsTypeAndOptions() throws {
        let card = try HADashboardParser.card(yaml: """
        type: tile
        entity: climate.living
        features:
          - type: target-temperature
          - type: custom:fancy-feature
            hvac_modes: [heat, cool]
        """)
        guard case let .tile(tile) = card.content else {
            Issue.record("not a tile")
            return
        }
        #expect(tile.features.count == 2)
        #expect(tile.features[0].kind == .targetTemperature)
        #expect(tile.features[1].kind == .unknown("custom:fancy-feature"))
        #expect(tile.features[1].raw["hvac_modes"]?.stringArrayValue == ["heat", "cool"])
        #expect(card.unknownTypes == ["tile:custom:fancy-feature"])
    }

    @Test func anUnknownBadgeIsKeptWithItsTypeAndConfiguration() {
        let view = HADashboardParser.view(from: [
            "badges": [
                "sensor.temperature",
                ["type": "custom:fancy-badge", "level": 3],
                ["type": "entity"],
            ],
        ])
        #expect(view.badges.count == 3)
        #expect(caseName(view.badges[0].content) == "entity")
        #expect(view.badges[1].content == .unknown)
        #expect(view.badges[1].type == "custom:fancy-badge")
        #expect(view.badges[1].raw["level"]?.intValue == 3)
        // An entity badge that names no entity cannot be one.
        #expect(view.badges[2].content == .unknown)
    }

    @Test func anUnknownActionAndConditionAreKeptByName() throws {
        let card = try HADashboardParser.card(yaml: """
        type: tile
        entity: light.ceiling
        tap_action:
          action: teleport
        visibility:
          - condition: sun
            after: sunset
        """)
        guard case let .tile(tile) = card.content else {
            Issue.record("not a tile")
            return
        }
        #expect(tile.tapAction == .unknown("teleport"))
        #expect(card.visibility == [.unknown("sun", configuration: ["condition": "sun", "after": "sunset"])])
    }

    @Test func anUnknownViewTypeIsUnknown() {
        #expect(HADashboardParser.view(from: ["type": "custom:grid-layout"]).type == .unknown)
    }

    @Test func unknownTypesAreFoundInsideStacksAndConditionalCards() throws {
        let view = HADashboardParser.view(from: try HADashboardValue(yaml: """
        cards:
          - type: vertical-stack
            cards:
              - type: custom:a
              - type: conditional
                conditions: []
                card:
                  type: custom:b
          - type: custom:a
        sections:
          - cards:
              - type: custom:c
        """))
        #expect(view.unknownCardTypes == ["custom:a", "custom:b", "custom:c"])
    }
}
