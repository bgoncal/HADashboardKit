import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

@MainActor
struct DashboardCardMoveTests {
    private static func card(_ name: String) -> HADashboardValue {
        ["type": "tile", "entity": .string("light.\(name)")]
    }

    private static let sections: HADashboardValue = [
        "views": [[
            "type": "sections",
            "sections": [["cards": [card("a"), card("b"), card("c")]], ["cards": [card("d")]]],
        ]],
    ]

    private static func place(_ card: Int, section: Int = 0) -> DashboardConfigPath {
        .section(section, inView: 0).appending("cards").appending(.index(card))
    }

    private func entities(_ configuration: HADashboardValue, section: Int) throws -> [String?] {
        let list = try DashboardDocument(raw: configuration)
            .value(at: .section(section, inView: 0).appending("cards"))
        return (list?.arrayValue ?? []).map { $0["entity"]?.stringValue }
    }

    @Test func aCardTakesThePlaceOfALaterOne() async throws {
        let store = DashboardEditStoreFake(Self.sections)
        let move = DashboardCardMove(from: Self.place(0), to: Self.place(2))
        #expect(await move.save(to: store, drawn: Self.sections))
        #expect(store.saved.count == 1)
        #expect(try entities(store.configuration, section: 0) == ["light.b", "light.c", "light.a"])
    }

    @Test func aCardGoesToAnotherSection() async throws {
        let store = DashboardEditStoreFake(Self.sections)
        let move = DashboardCardMove(from: Self.place(1), to: Self.place(0, section: 1))
        #expect(await move.save(to: store, drawn: Self.sections))
        #expect(try entities(store.configuration, section: 0) == ["light.a", "light.c"])
        #expect(try entities(store.configuration, section: 1) == ["light.b", "light.d"])
    }

    @Test func nothingMovesWhenAnotherDeviceChangedTheList() async {
        let other: HADashboardValue = [
            "views": [["type": "sections", "sections": [["cards": [Self.card("b"), Self.card("a")]], ["cards": []]]]],
        ]
        let store = DashboardEditStoreFake(other)
        let move = DashboardCardMove(from: Self.place(0), to: Self.place(1))
        #expect(await move.save(to: store, drawn: Self.sections) == false)
        #expect(store.saved.isEmpty)
    }

    @Test func aChangeElsewhereIsKept() async throws {
        var changed = try DashboardDocument(raw: Self.sections)
        changed = try changed.setting("Renamed", at: ["title"])
        let store = DashboardEditStoreFake(changed.raw)
        let move = DashboardCardMove(from: Self.place(0), to: Self.place(1))
        #expect(await move.save(to: store, drawn: Self.sections))
        #expect(store.configuration["title"] == "Renamed")
    }

    @Test func aNullTheServerKeepsIsNoChangeAndStays() async throws {
        let kept: HADashboardValue = .object([
            "views": .array([.object(["cards": .array([
                .object(["type": "tile", "entity": "light.a", "name": .null]),
                Self.card("b"),
            ])])]),
        ])
        let drawn: HADashboardValue = ["views": [["cards": [Self.card("a"), Self.card("b")]]]]
        let store = DashboardEditStoreFake(kept)
        let list = DashboardConfigPath.view(0).appending("cards")
        let move = DashboardCardMove(from: list.appending(.index(0)), to: list.appending(.index(1)))
        #expect(await move.save(to: store, drawn: drawn))
        let moved = try DashboardDocument(raw: store.configuration).value(at: list.appending(.index(1)))
        #expect(moved?.objectValue?["name"] == .null)
    }

    @Test func aCardThatIsNotSavedDidNotMove() async {
        let store = DashboardEditStoreFake(Self.sections)
        store.saveError = DashboardEditStoreError.failed("No")
        let move = DashboardCardMove(from: Self.place(0), to: Self.place(1))
        #expect(await move.save(to: store, drawn: Self.sections) == false)
    }

    @Test func aCardDroppedInTheOtherColumnOfASidebarViewGoesThere() throws {
        let sidebar: HADashboardValue = ["position": "sidebar"]
        let document = DashboardDocument(raw: ["views": [[
            "type": "sidebar",
            "cards": [Self.card("a"), ["type": "tile", "entity": "light.b", "view_layout": sidebar]],
        ]]])
        let list = DashboardConfigPath.view(0).appending("cards")
        let there = try DashboardCardMove(from: list.appending(.index(0)), to: list.appending(.index(1)))
            .applied(to: document)
        #expect(try there.value(at: list.appending(.index(1)))?["view_layout"] == sidebar)
        let back = try DashboardCardMove(from: list.appending(.index(1)), to: list.appending(.index(0)))
            .applied(to: document)
        #expect(try back.value(at: list.appending(.index(0)))?["view_layout"] == nil)
    }

    /// Put before a card of the other column, it goes to that column, whichever card has the place it takes.
    @Test func theCardItIsPutBesideSaysTheColumn() throws {
        let sidebar: HADashboardValue = ["position": "sidebar"]
        let document = DashboardDocument(raw: ["views": [[
            "type": "sidebar",
            "cards": [Self.card("a"), Self.card("b"), ["type": "tile", "entity": "light.c", "view_layout": sidebar]],
        ]]])
        let list = DashboardConfigPath.view(0).appending("cards")
        let before = try DashboardCardMove(
            from: list.appending(.index(0)),
            to: list.appending(.index(1)),
            beside: list.appending(.index(2))
        ).applied(to: document)
        #expect(try before.value(at: list.appending(.index(1)))?["view_layout"] == sidebar)
        let last = try DashboardCardMove(
            from: list.appending(.index(0)),
            to: list.appending(.index(2)),
            beside: list.appending(.index(2))
        ).applied(to: document)
        #expect(try last.value(at: list.appending(.index(2)))?["view_layout"] == sidebar)
    }

    @Test func aCardCanBePutAfterTheLastOfAnotherSection() throws {
        let document = DashboardDocument(raw: Self.sections)
        let end = try document.count(at: DashboardConfigPath.section(1, inView: 0).appending("cards"))
        let there = DashboardConfigPath.section(1, inView: 0).appending(["cards", .index(end)])
        let card = try document.value(at: Self.place(0))
        let moved = try DashboardCardMove(from: Self.place(0), to: there).applied(to: document)
        #expect(try moved.value(at: there) == card)
    }

    @Test func onlyCardsOfTheConfigurationCanMove() {
        #expect(DashboardCardMove.isCard(at: Self.place(2), in: Self.sections))
        #expect(!DashboardCardMove.isCard(at: Self.place(3), in: Self.sections))
        #expect(!DashboardCardMove.isCard(at: .section(0, inView: 0), in: Self.sections))
        let generated: HADashboardValue = ["views": [["strategy": ["type": "home"]]]]
        #expect(!DashboardCardMove.isCard(at: Self.place(0), in: generated))
    }
}
