import Foundation
import HADashboardKit
import Testing

/// A dashboard reads the same whatever it was written in, and only a document that is not a
/// dashboard at all is an error.
struct ParserSourcesTests {
    private static let yaml = """
    title: Home
    views:
      - title: Overview
        path: overview
        type: sections
        sections:
          - cards:
              - type: tile
                entity: light.ceiling
    """

    private static let json = """
    {"title": "Home", "views": [{"title": "Overview", "path": "overview", "type": "sections",
      "sections": [{"cards": [{"type": "tile", "entity": "light.ceiling"}]}]}]}
    """

    @Test func yamlAndJSONReadTheSame() throws {
        let fromYAML = try HADashboardParser.dashboard(yaml: Self.yaml)
        let fromJSON = try HADashboardParser.dashboard(json: Data(Self.json.utf8))
        #expect(fromYAML == fromJSON)
        #expect(fromYAML.title == "Home")
        #expect(fromYAML.views.count == 1)
        #expect(fromYAML.views[0].sections[0].cards[0].type == "tile")
    }

    @Test func valuesBuiltInMemoryReadTheSame() throws {
        let value: HADashboardValue = [
            "title": "Home",
            "views": [[
                "title": "Overview",
                "path": "overview",
                "type": "sections",
                "sections": [["cards": [["type": "tile", "entity": "light.ceiling"]]]],
            ]],
        ]
        #expect(try HADashboardParser.dashboard(from: value) == HADashboardParser.dashboard(yaml: Self.yaml))
    }

    @Test func invalidYAMLIsAnError() {
        #expect {
            try HADashboardParser.dashboard(yaml: "views: [unclosed")
        } throws: { error in
            if case .invalidYAML = error as? HADashboardParserError {
                return true
            }
            return false
        }
    }

    @Test func invalidJSONIsAnError() {
        #expect {
            try HADashboardParser.dashboard(json: Data("{not json".utf8))
        } throws: { error in
            if case .invalidJSON = error as? HADashboardParserError {
                return true
            }
            return false
        }
    }

    @Test(arguments: ["- a\n- b", "just text", "42"])
    func aDocumentThatIsNotAMappingIsNotADashboard(yaml: String) {
        #expect(throws: HADashboardParserError.notADashboard) {
            try HADashboardParser.dashboard(yaml: yaml)
        }
    }

    @Test func anEmptyDashboardIsADashboard() throws {
        let dashboard = try HADashboardParser.dashboard(yaml: "title: Empty")
        #expect(dashboard.views.isEmpty)
        #expect(dashboard.strategy == nil)
    }

    @Test func aStrategyIsKeptAsWritten() throws {
        let dashboard = try HADashboardParser.dashboard(yaml: """
        strategy:
          type: home
          favorite_entities:
            - light.ceiling
        """)
        #expect(dashboard.strategy?.type == "home")
        #expect(dashboard.strategy?.options["favorite_entities"]?.stringArrayValue == ["light.ceiling"])
        #expect(dashboard.views.isEmpty)
    }

    @Test func oneCardAndOneViewCanBeReadOnTheirOwn() throws {
        let card = try HADashboardParser.card(yaml: "type: tile\nentity: light.ceiling")
        #expect(card.type == "tile")
        let view = HADashboardParser.view(from: ["title": "One", "cards": [["type": "heading"]]])
        #expect(view.title == "One")
        #expect(view.cards.count == 1)
    }
}
