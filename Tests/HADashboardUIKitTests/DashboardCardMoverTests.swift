@testable import HADashboardUIKit
import SwiftUI
import Testing

@MainActor
struct DashboardCardMoverTests {
    private let view = HADashboardParser.view(from: [
        "cards": [["type": "tile", "entity": "light.a"], ["type": "tile", "entity": "light.b"]],
    ])

    private func path(_ card: Int, view: Int = 3) -> DashboardConfigPath {
        .view(view).appending("cards").appending(.index(card))
    }

    private func mover(
        canMove: @escaping (DashboardConfigPath) -> Bool = { _ in true },
        move: @escaping @MainActor (DashboardCardMove) -> Void = { _ in }
    ) -> DashboardCardMover {
        DashboardCardMover(viewIndex: 3, token: { "now" }, canMove: canMove, move: move)
    }

    @Test func thereIsNoneUntilTheAppSetsOne() {
        var environment = EnvironmentValues()
        #expect(environment.dashboardCardMover == nil)
        environment.dashboardCardMover = mover()
        #expect(environment.dashboardCardMover != nil)
    }

    @Test func aCardIsWhereItsConfigurationIs() {
        #expect(mover().place(of: view.cards[1], in: ["cards"]) == path(1))
        #expect(mover().place(of: view.cards[1], in: nil) == nil)
        #expect(mover(canMove: { _ in false }).place(of: view.cards[1], in: ["cards"]) == nil)
    }

    @Test func aSectionsCardsAreInTheSection() {
        let view = HADashboardParser.view(from: [
            "type": "sections",
            "sections": [["cards": []], ["cards": [["type": "tile", "entity": "light.a"]]]],
        ])
        #expect(DashboardSectionsView.cardList(of: view.sections[1]) == ["sections", 1, "cards"])
    }

    @Test func aDroppedCardMovesToThePlaceOfTheOther() {
        var moves: [DashboardCardMove] = []
        let mover = mover { moves.append($0) }
        #expect(mover.drop([mover.payload(for: path(0))], on: path(1)))
        #expect(moves == [DashboardCardMove(from: path(0), to: path(1))])
    }

    @Test func whatIsNoOtherCardOfTheViewIsNotTaken() {
        var moves: [DashboardCardMove] = []
        let mover = mover { moves.append($0) }
        let old = DashboardDragPayload(path: path(0), token: "before").string
        let badge = DashboardDragPayload(path: ["views", 3, "badges", 0], token: "now").string
        for dropped in ["Some text", old, badge, mover.payload(for: path(1)), mover.payload(for: path(0, view: 2))] {
            #expect(!mover.drop([dropped], on: path(1)))
        }
        #expect(moves.isEmpty)
    }
}
