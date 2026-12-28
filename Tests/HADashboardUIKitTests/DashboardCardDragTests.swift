import Combine
import Foundation
@testable import HADashboardUIKit
import Testing

/// The cards of a view while one of them is dragged over it.
@MainActor
struct DashboardCardDragTests {
    private let collection = DashboardCardCollection(list: ["cards"])
    private let view = DashboardConfigPath.view(0)
    private let arrangement: DashboardCardArrangement
    private let ids: [DashboardReorderableCard.ID]

    /// Four cards, one under the other, 100 points high.
    init() {
        let cards = HADashboardParser.view(from: ["cards": .array(["a", "b", "c", "d"].map {
            ["type": "tile", "entity": .string("light.\($0)")]
        })]).cards.map { DashboardReorderableCard($0, scope: "card") }
        self.arrangement = DashboardCardArrangement([collection: cards])
        self.ids = cards.map(\.id)
    }

    /// Draws the cards as they are now, as a layout does after each change.
    private func layOut(_ drag: DashboardCardDrag) {
        let cards = (drag.preview ?? arrangement).cards[collection] ?? []
        drag.frames = Dictionary(uniqueKeysWithValues: cards.enumerated().map { index, item in
            (item.id, CGRect(x: 0, y: CGFloat(index) * 100, width: 300, height: 100))
        })
    }

    private func names(_ drag: DashboardCardDrag) -> String {
        ((drag.preview ?? arrangement).cards[collection] ?? [])
            .compactMap { $0.card.entityId?.split(separator: ".").last }.joined()
    }

    private func lifted(_ index: Int) -> DashboardCardDrag {
        let drag = DashboardCardDrag()
        layOut(drag)
        drag.lift(ids[index])
        return drag
    }

    private func move(_ drag: DashboardCardDrag, to y: CGFloat) {
        drag.move(to: CGPoint(x: 150, y: y), from: arrangement)
        layOut(drag)
    }

    @Test func theOthersMakeRoomAsTheCardGoes() {
        let drag = lifted(0)
        #expect(drag.takesDrag)
        move(drag, to: 50)
        #expect(names(drag) == "abcd")
        #expect(drag.dragged == ids[0])
        move(drag, to: 150)
        #expect(names(drag) == "bacd")
        move(drag, to: 350)
        #expect(names(drag) == "bcda")
        move(drag, to: 50)
        #expect(names(drag) == "abcd")
    }

    /// Of two of different sizes the finger can still be on the other one once it made room.
    @Test func aCardMakesRoomOnceUntilTheFingerLeavesIt() {
        let drag = lifted(0)
        drag.move(to: CGPoint(x: 150, y: 150), from: arrangement)
        #expect(names(drag) == "bacd")
        // Not laid out again: the finger is still on b.
        drag.move(to: CGPoint(x: 150, y: 155), from: arrangement)
        #expect(names(drag) == "bacd")
        // Between the cards, and back on it.
        drag.move(to: CGPoint(x: 400, y: 155), from: arrangement)
        drag.move(to: CGPoint(x: 150, y: 155), from: arrangement)
        #expect(names(drag) == "abcd")
    }

    /// SwiftUI asks for what is dragged again whenever the card is drawn, as it is when it moves.
    @Test func aCardThatIsLiftedAgainWhileItIsDraggedGoesOn() {
        let drag = lifted(0)
        for y in stride(from: 150, to: 200, by: 10) {
            drag.move(to: CGPoint(x: 150, y: CGFloat(y)), from: arrangement)
            drag.lift(ids[0])
            #expect(names(drag) == "bacd")
        }
        // Let go outside and lifted anew, it begins anew.
        drag.leave()
        drag.lift(ids[0])
        drag.move(to: CGPoint(x: 150, y: 150), from: arrangement)
        #expect(names(drag) == "bacd")
    }

    /// Each change is animated: told again and again, the cards would never arrive.
    @Test func onlyWhatChangesIsTold() {
        let drag = lifted(0)
        var told = 0
        let watching = drag.objectWillChange.sink { told += 1 }
        defer { watching.cancel() }
        move(drag, to: 150)
        #expect(told == 2)
        for y in stride(from: 150, to: 190, by: 5) {
            move(drag, to: CGFloat(y))
        }
        #expect(told == 2)
        move(drag, to: 250)
        #expect(told == 3)
    }

    @Test func everythingGoesBackWhenTheFingerLeavesTheView() {
        let drag = lifted(0)
        move(drag, to: 350)
        drag.leave()
        #expect(drag.preview == nil)
        #expect(drag.dragged == nil)
        // Back over the view, the card is still held.
        layOut(drag)
        move(drag, to: 150)
        #expect(names(drag) == "bacd")
    }

    @Test func theDropIsMadeWhereTheCardIsDrawn() throws {
        let drag = lifted(0)
        move(drag, to: 350)
        let made = try #require(drag.drop(on: arrangement, view: view))
        let list = view.appending("cards")
        #expect(made == DashboardCardMove(
            from: list.appending(.index(0)),
            to: list.appending(.index(3)),
            beside: list.appending(.index(3))
        ))
        // Drawn there until it is saved, and no other card is taken until then.
        #expect(names(drag) == "bcda")
        #expect(drag.dragged == nil)
        drag.lift(ids[1])
        #expect(!drag.takesDrag)
        drag.leave()
        #expect(names(drag) == "bcda")
        drag.finish()
        #expect(drag.preview == nil)
        drag.lift(ids[1])
        #expect(drag.takesDrag)
    }

    @Test func aCardDroppedWhereItWasChangesNothing() {
        let drag = lifted(1)
        #expect(drag.drop(on: arrangement, view: view) == nil)
        drag.lift(ids[1])
        move(drag, to: 350)
        move(drag, to: 150)
        #expect(names(drag) == "abcd")
        #expect(drag.drop(on: arrangement, view: view) == nil)
        #expect(!drag.takesDrag)
        #expect(drag.preview == nil)
    }

    /// A text dragged in from another app, after a card was lifted and let go.
    @Test func onlyTheLiftedCardIsTaken() {
        let drag = lifted(0)
        #expect(drag.takes([DashboardCardDrag.provider(for: ids[0])]))
        #expect(!drag.takes([DashboardCardDrag.provider(for: ids[1])]))
        #expect(!drag.takes([NSItemProvider(object: "A text" as NSString)]))
        #expect(!drag.takes([]))
        #expect(!DashboardCardDrag().takes([DashboardCardDrag.provider(for: ids[0])]))
    }

    @Test func whatIsNotOfTheViewIsNotTaken() {
        let drag = DashboardCardDrag()
        layOut(drag)
        #expect(!drag.takesDrag)
        move(drag, to: 150)
        #expect(drag.preview == nil)
        #expect(drag.dragged == nil)
    }
}
