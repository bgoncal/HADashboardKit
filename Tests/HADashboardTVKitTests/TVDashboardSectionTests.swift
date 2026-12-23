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
}
#endif
