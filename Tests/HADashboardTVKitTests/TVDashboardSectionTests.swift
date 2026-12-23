#if os(tvOS)
@testable import HADashboardTVKit
import Testing

@MainActor
struct TVDashboardSectionTests {
    private let condition: HADashboardValue = [["condition": "state", "entity": "light.a", "state": "on"]]

    private func conditions(_ cards: [HADashboardValue]) -> [[HADashboardCondition]]? {
        TVDashboardSectionView.cardConditions(cards.map(HADashboardParser.card(from:)))
    }

    @Test func aSectionWithACardThatAlwaysShowsAlwaysDoes() {
        #expect(conditions([
            ["type": "tile", "entity": "light.a", "visibility": condition],
            ["type": "tile", "entity": "light.b"],
        ]) == nil)
    }

    @Test func aHeadingAloneDoesNotKeepASectionUp() {
        #expect(conditions([
            ["type": "heading", "heading": "Lights"],
            ["type": "tile", "entity": "light.a", "visibility": condition],
        ])?.count == 1)
    }

    @Test func aConditionalCardCountsItsOwnConditions() {
        #expect(conditions([
            ["type": "conditional", "conditions": condition, "card": ["type": "tile", "entity": "light.a"]],
        ])?.first?.count == 1)
    }

    @Test func anEmptySectionHasNoConditions() {
        #expect(conditions([]) == nil)
    }

    private func isShown(_ cards: [HADashboardValue]) -> Bool {
        HADashboardParser.view(from: ["type": "sections", "sections": [["cards": .array(cards)]]])
            .sections[0].hasCardsOnTV
    }

    @Test func aSectionOfWhatIsNotOnTheTVIsLeftOut() {
        #expect(!isShown([["type": "heading", "heading": "System"], ["type": "updates"], ["type": "repairs"]]))
        #expect(isShown([["type": "updates"], ["type": "tile", "entity": "light.a"]]))
        #expect(isShown([["type": "heading", "heading": "Only a title"]]))
        #expect(!isShown([]))
    }

    private func order(sections: [HADashboardValue], sidebar: HADashboardValue) -> [String?] {
        let view = HADashboardParser.view(from: [
            "type": "sections", "sections": .array(sections),
            "sidebar": ["sections": [sidebar], "visibility": [["condition": "view_columns", "min": 2]]],
        ])
        let context = TVDashboardPreviewFixtures.context
        return view.sectionsOnTV(
            wide: context.conditionContext(viewColumns: TVDashboardMetrics.viewColumns),
            oneColumn: context.conditionContext(viewColumns: 1)
        ).map { section in
            section.cards.lazy.compactMap { card in
                if case let .heading(heading) = card.content {
                    heading.heading
                } else {
                    nil
                }
            }.first
        }
    }

    private func section(_ heading: String, visibility: HADashboardValue = []) -> HADashboardValue {
        ["cards": [["type": "heading", "heading": .string(heading)]], "visibility": visibility]
    }

    /// The home's summaries are in a sidebar on a wide screen, and under the favorites in one column.
    @Test func whatOneColumnHasOfTheSidebarIsWhereItPutsIt() {
        let summaries = section("Summaries", visibility: [["condition": "view_columns", "max": 1]])
        #expect(order(
            sections: [section("Favorites"), summaries, section("Ground floor")],
            sidebar: section("Sidebar")
        ) == ["Favorites", "Summaries", "Ground floor"])
    }

    @Test func aSidebarOfItsOwnComesLast() {
        #expect(order(
            sections: [section("Lights"), section("Climate")],
            sidebar: section("Sidebar")
        ) == ["Lights", "Climate", "Sidebar"])
    }
}
#endif
