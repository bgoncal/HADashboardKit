@testable import HADashboardPanelsKit
@testable import HADashboardUIKit
import Testing

@MainActor
struct DashboardCardMoverHostTests {
    private func mover(drawn: HADashboardValue, urlPath: String? = nil) -> DashboardCardMover {
        DashboardCardMover(
            host: DashboardPanelsPreviewHost(context: DashboardContext()),
            urlPath: urlPath,
            viewIndex: 0,
            drawn: drawn,
            queue: DashboardCardMoveQueue()
        ) { _ in }
    }

    private let cards: HADashboardValue = ["views": [["cards": [["type": "tile", "entity": "light.a"]]]]]
    private let place: DashboardConfigPath = ["views", 0, "cards", 0]

    @Test func onlyWhatTheConfigurationHasCanMove() {
        let card = HADashboardParser.view(from: ["cards": [["type": "tile", "entity": "light.a"]]]).cards[0]
        #expect(mover(drawn: cards).place(of: card, in: ["cards"]) == place)
        let generated: HADashboardValue = ["strategy": ["type": "original-states"]]
        #expect(mover(drawn: generated).place(of: card, in: ["cards"]) == nil)
    }

    @Test func aDragOnlyCountsOnTheDashboardItBeganOn() {
        let payload = mover(drawn: cards).payload(for: place)
        #expect(mover(drawn: cards).payload(for: place) == payload)
        #expect(mover(drawn: cards, urlPath: "other").payload(for: place) != payload)
        #expect(mover(drawn: ["views": []]).payload(for: place) != payload)
    }
}
