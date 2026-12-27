import HADashboardKit
import Testing

/// The shape of what comes out: where cards are found, what keeps its raw configuration, and that
/// identities are stable.
struct StructureTests {
    private static let yaml = """
    title: Home
    views:
      - title: Overview
        path: overview
        type: sections
        theme: midnight
        badges:
          - type: entity
            entity: sensor.temperature
            custom_option: 1
        header:
          card:
            type: markdown
            content: Hello
        sections:
          - type: grid
            dense: true
            cards:
              - type: tile
                entity: light.ceiling
                features:
                  - type: light-brightness
                    custom_option: 2
              - type: heading
                heading: Kitchen
                badges:
                  - type: entity
                    entity: sensor.kitchen
                    custom_option: 3
        sidebar:
          sections:
            - cards:
                - type: custom:in-sidebar
      - title: Old style
        cards:
          - type: tile
            entity: light.lamp
    """

    @Test func everyCardOfAViewIsFoundWhereverTheViewKeepsIt() throws {
        let dashboard = try HADashboardParser.dashboard(yaml: Self.yaml)
        #expect(dashboard.views[0].allCards.map(\.type) == ["tile", "heading", "custom:in-sidebar"])
        #expect(dashboard.views[1].allCards.map(\.type) == ["tile"])
    }

    @Test func viewsSectionsCardsBadgesAndFeaturesKeepWhatWasWritten() throws {
        let view = try HADashboardParser.dashboard(yaml: Self.yaml).views[0]
        #expect(view.raw["theme"]?.stringValue == "midnight")
        #expect(view.sections[0].raw["dense"]?.boolValue == true)
        #expect(view.badges[0].raw["custom_option"]?.intValue == 1)
        guard case let .tile(tile) = view.sections[0].cards[0].content,
              case let .heading(heading) = view.sections[0].cards[1].content else {
            Issue.record("the cards were not read into their cases")
            return
        }
        #expect(tile.features[0].raw["custom_option"]?.intValue == 2)
        #expect(heading.badges[0].raw["custom_option"]?.intValue == 3)
        #expect(heading.badges[0].type == "entity")
        #expect(view.sections[0].cards[0].raw["entity"]?.stringValue == "light.ceiling")
    }

    @Test func parsingTheSameDashboardTwiceGivesTheSameIdentities() throws {
        let first = try HADashboardParser.dashboard(yaml: Self.yaml)
        let second = try HADashboardParser.dashboard(yaml: Self.yaml)
        #expect(first == second)
        #expect(first.views[0].allCards.map(\.id) == second.views[0].allCards.map(\.id))
        let ids = first.views[0].sections[0].cards.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func aGeneratedViewKeepsItsStrategyAndHasNoContentYet() {
        let view = HADashboardParser.view(from: [
            "title": "Kitchen",
            "path": "areas-kitchen",
            "strategy": ["type": "home-area", "area": "kitchen"],
        ])
        #expect(view.strategy?.type == "home-area")
        #expect(view.strategy?.options["area"]?.stringValue == "kitchen")
        #expect(view.allCards.isEmpty)
    }

    @Test func aSubviewSaysWhereItGoesBack() {
        let view = HADashboardParser.view(from: ["subview": true, "back_path": "/lovelace/home"])
        #expect(view.isSubview)
        #expect(view.backPath == "/lovelace/home")
    }

    @Test func cardsAndSectionsKnowTheirPlaceInTheConfiguration() throws {
        let view = try #require(try HADashboardParser.dashboard(yaml: Self.yaml).views.first)
        #expect(view.sections.map(\.configIndex) == [0])
        #expect(view.sections[0].cards.map(\.configIndex) == [0, 1])
        #expect(view.header?.card?.configIndex == nil)
    }

    @Test func aSectionsTitleIsNoCardOfTheConfiguration() {
        let view = HADashboardParser.view(from: [
            "type": "sections",
            "sections": [
                [
                    "title": "Kitchen",
                    "cards": [["type": "tile", "entity": "light.one"], ["type": "tile", "entity": "light.two"]],
                ],
            ],
        ])
        #expect(view.sections[0].cards.map(\.configIndex) == [nil, 0, 1])
    }
}
