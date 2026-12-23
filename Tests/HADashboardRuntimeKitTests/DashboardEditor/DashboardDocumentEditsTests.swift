import HADashboardKit
import HADashboardRuntimeKit
import Testing

/// `test/panels/lovelace/editor/config-util.test.ts`, and what it leaves untested of
/// `config-util.ts`.
@Suite("Dashboard editor: edits")
struct DashboardDocumentEditsTests {
    private func document(_ views: [HADashboardValue]) -> DashboardDocument {
        DashboardDocument(raw: ["views": .array(views)])
    }

    private func titles(_ document: DashboardDocument) -> [String] {
        document.views.compactMap { $0["title"]?.stringValue }
    }

    private let lettered = DashboardDocument(raw: [
        "views": [["title": "a"], ["title": "b"], ["title": "c"], ["title": "d"]],
    ])

    // MARK: moveCardToContainer

    @Test func movesACardToAnEmptyView() throws {
        let config = document([[:], ["cards": [["type": "card1"], ["type": "card2"]]]])
        #expect(try config.movingCard(["views", 1, "cards", 0], to: ["views", 0])
            == document([["cards": [["type": "card1"]]], ["cards": [["type": "card2"]]]]))
    }

    @Test func movesACardToTheEndOfAnotherView() throws {
        let config = document([
            ["cards": [["type": "v1-c1"], ["type": "v1-c2"]]],
            ["cards": [["type": "v2-c1"], ["type": "v2-c2"]]],
        ])
        #expect(try config.movingCard(["views", 1, "cards", 0], to: ["views", 0]) == document([
            ["cards": [["type": "v1-c1"], ["type": "v1-c2"], ["type": "v2-c1"]]],
            ["cards": [["type": "v2-c2"]]],
        ]))
        #expect(throws: DashboardConfigEditError.sameContainer) {
            try config.movingCard(["views", 1, "cards", 0], to: ["views", 1])
        }
    }

    // MARK: moveView, indexAfterMove

    @Test func movesViews() throws {
        #expect(try titles(lettered.movingView(from: 0, to: 2)) == ["b", "c", "a", "d"])
        #expect(try titles(lettered.movingView(from: 3, to: 1)) == ["a", "d", "b", "c"])
    }

    @Test func indexAfterMoveMatchesWhereViewsGo() throws {
        for from in 0 ..< 4 {
            for to in 0 ..< 4 {
                let result = try lettered.movingView(from: from, to: to)
                for index in 0 ..< 4 {
                    let after = DashboardDocument.index(index, afterMovingFrom: from, to: to)
                    #expect(result.views[after] == lettered.views[index], "view \(index) after \(from) to \(to)")
                }
            }
        }
    }

    // MARK: duplicateSection

    @Test func duplicatesASectionRightAfterIt() throws {
        let button: HADashboardValue = ["type": "grid", "column_span": 2, "cards": [["type": "button"]]]
        let heading: HADashboardValue = ["type": "grid", "cards": [["type": "heading"]]]
        let result = try document([["sections": [button, heading]]]).duplicatingSection(.section(0, inView: 0))
        #expect(result == document([["sections": [button, button, heading]]]))
        #expect(throws: DashboardConfigEditError.missingItem(.section(5, inView: 0))) {
            try result.duplicatingSection(.section(5, inView: 0))
        }
    }

    // MARK: adoptViewLayout

    @Test func takesTheOtherCardsLayout() {
        let card: HADashboardValue = ["type": "card1", "view_layout": ["position": "sidebar"]]
        #expect(DashboardDocument.adoptingViewLayout(
            of: ["type": "card2", "view_layout": ["position": "main"]],
            card: card
        ) == ["type": "card1", "view_layout": ["position": "main"]])
        #expect(DashboardDocument.adoptingViewLayout(of: ["type": "card2"], card: card) == ["type": "card1"])
    }

    // MARK: Cards and badges

    @Test func addsCardsToListsAndSlots() throws {
        let config = document([["cards": [
            ["type": "vertical-stack", "cards": [["type": "a"]]],
            ["type": "conditional"],
        ]]])
        let stack: DashboardConfigPath = ["views", 0, "cards", 0]
        let conditional: DashboardConfigPath = ["views", 0, "cards", 1, "card"]
        let result = try config.addingCard(["type": "b"], to: stack)
            .addingCard(["type": "c"], at: stack.appending("cards"))
            .addingCards([["type": "d"], ["type": "e"]], to: stack)
            .addingCard(["type": "only"], at: conditional)
            .addingCard(["type": "other"], at: conditional)
        #expect(try result.value(at: stack.appending("cards"))?.arrayValue?.compactMap { $0["type"]?.stringValue }
            == ["a", "b", "c", "d", "e"])
        #expect(try result.value(at: conditional) == ["type": "other"])
    }

    @Test(arguments: [(0, 1, ["b", "a", "c"]), (0, 99, ["b", "c", "a"]), (2, -3, ["c", "a", "b"])])
    func movesACardToAPosition(from: Int, to: Int, expected: [String]) throws {
        let config = document([["cards": [["type": "a"], ["type": "b"], ["type": "c"]]]])
        let result = try config.movingCard(["views", 0, "cards", .index(from)], toIndex: to)
        #expect(result.views[0]["cards"]?.arrayValue?.compactMap { $0["type"]?.stringValue } == expected)
    }

    @Test func findsTheSectionOfACard() throws {
        let section: HADashboardValue = ["type": "grid", "column_span": 3, "cards": [["type": "a"]]]
        let config = document([["sections": [section, ["strategy": ["type": "x"]]], "cards": [["type": "b"]]]])
        #expect(try config.section(ofCard: ["views", 0, "sections", 0, "cards", 0]) == section)
        #expect(try config.section(ofCard: ["views", 0, "sections", 0, "cards"]) == section)
        #expect(try config.section(ofCard: ["views", 0, "sections", 1, "cards", 0]) == nil)
        #expect(try config.section(ofCard: ["views", 0, "cards", 0]) == nil)
    }

    @Test func addsBadges() throws {
        let result = try document([[:]]).addingBadges(["sensor.a"], to: .view(0)).addingBadges(
            [["type": "b"]],
            to: .view(0)
        )
        #expect(result == document([["badges": ["sensor.a", ["type": "b"]]]]))
    }

    // MARK: Pasting

    @Test func pastesAfterOrInPlace() throws {
        let config = document([["cards": [["type": "a"], ["type": "b"]]]])
        let first: DashboardConfigPath = ["views", 0, "cards", 0]
        #expect(try config.pasting(["type": "p"], at: first)
            == document([["cards": [["type": "a"], ["type": "p"], ["type": "b"]]]]))
        #expect(try config.pasting(["type": "p"], at: first, replacing: true)
            == document([["cards": [["type": "p"], ["type": "b"]]]]))
    }

    @Test func aCardPastedInTheSidebarGoesToTheSidebar() throws {
        let config = document([["cards": [["type": "a", "view_layout": ["position": "sidebar"]]]]])
        let result = try config.pasting(["type": "p"], at: ["views", 0, "cards", 0], adoptingLayout: true)
        #expect(try result.value(at: ["views", 0, "cards", 1])
            == ["type": "p", "view_layout": ["position": "sidebar"]])
    }

    // MARK: Sections

    @Test func droppingACardMakesASection() throws {
        let config = document([["sections": [["cards": [["type": "tile"], ["type": "heading", "heading": "H"]]]]]])
        let cards: DashboardConfigPath = ["views", 0, "sections", 0, "cards"]
        let withTile = try config.movingCardToNewSection(
            cards.appending(0),
            view: .view(0),
            defaultHeading: "New section"
        )
        #expect(try withTile.value(at: .section(1, inView: 0))
            == ["type": "grid", "cards": [["type": "heading", "heading": "New section"], ["type": "tile"]]])
        let withHeading = try config.movingCardToNewSection(
            cards.appending(1),
            view: .view(0),
            defaultHeading: "New section"
        )
        #expect(try withHeading.value(at: .section(1, inView: 0))
            == ["type": "grid", "cards": [["type": "heading", "heading": "H"]]])
        #expect(try withHeading.count(at: cards) == 1)
    }

    @Test func aSectionTitleBecomesAHeading() throws {
        let config = document([["sections": [["title": "Old", "cards": [["type": "a"]], "x": 1], ["cards": []]]]])
        #expect(try config.migratingSectionTitle(at: .section(0, inView: 0)) == document([["sections": [
            ["cards": [["type": "heading", "heading": "Old"], ["type": "a"]], "x": 1],
            ["cards": []],
        ]]]))
        #expect(try config.migratingSectionTitle(at: .section(1, inView: 0)) == config)
    }

    // MARK: Views and the dashboard

    @Test func viewsKeepTheirOwnAddresses() throws {
        let config = document([["path": "a"], ["path": "b"]])
        #expect(throws: DashboardConfigEditError.sameViewPath("a")) { try config.addingView(["path": "a"]) }
        #expect(throws: DashboardConfigEditError.sameViewPath("a")) {
            try config.replacingView(at: 1, with: ["path": "a"])
        }
        #expect(try config.replacingView(at: 0, with: ["path": "a", "title": "A"])
            == document([["path": "a", "title": "A"], ["path": "b"]]))
        #expect(try config.addingView(["title": "No address"]).views.count == 3)
        let twice = try config.addingView(["path": "a"], tolerantPath: true).addingView(
            ["path": "a"],
            tolerantPath: true
        )
        #expect(twice.views.compactMap { $0["path"]?.stringValue } == ["a", "b", "a-2", "a-3"])
    }

    @Test func movesAViewToAnotherDashboard() throws {
        let (from, to) = try document([["path": "a"], ["path": "b"]])
            .movingView(at: 0, toDashboard: document([["path": "a", "title": "There"]]))
        #expect(from == document([["path": "b"]]))
        #expect(to == document([["path": "a", "title": "There"], ["path": "a-2"]]))
        #expect(throws: DashboardConfigEditError.nothingToMove(.view(9))) {
            try lettered.movingView(at: 9, toDashboard: lettered)
        }
    }

    @Test func deletesAView() throws {
        #expect(try titles(lettered.deletingView(at: 1)) == ["a", "c", "d"])
    }

    @Test func theTitleIsSetAndTakenOut() throws {
        #expect(try lettered.settingTitle("Home").title == "Home")
        #expect(try lettered.settingTitle("Home").settingTitle("") == lettered)
        #expect(try lettered.settingTitle(nil) == lettered)
    }

    @Test func viewsHaveALayout() {
        let config = document([
            ["type": "sidebar"], ["panel": true], ["sections": []], ["cards": []], [:], ["type": "custom:x"],
        ])
        #expect((0 ..< 7).map { config.viewType(at: $0) }
            == [.sidebar, .panel, .sections, .masonry, .sections, .unknown, nil])
    }
}
