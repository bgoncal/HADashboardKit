import HADashboardKit
import HADashboardRuntimeKit
import Testing

/// `test/panels/lovelace/editor/lovelace-path.test.ts`, the part about configurations.
@Suite("Dashboard editor: reading and writing by address")
struct DashboardDocumentTests {
    private let config = DashboardDocument(raw: [
        "views": [
            [
                "title": "Home",
                "badges": [
                    ["type": "entity", "entity": "sensor.badge0"],
                    ["type": "entity", "entity": "sensor.badge1"],
                ],
                "cards": [["type": "v0-c0"], ["type": "v0-c1"]],
            ],
            [
                "title": "Areas",
                "sections": [
                    ["type": "grid", "cards": [["type": "s0-c0"], ["type": "s0-c1"], ["type": "s0-c2"]]],
                    ["type": "grid", "cards": [["type": "s1-c0"]]],
                    ["strategy": ["type": "areas"]],
                ],
            ],
            ["strategy": ["type": "original-states"]],
        ],
    ])

    private func types(_ document: DashboardDocument, _ path: DashboardConfigPath) throws -> [String] {
        try document.value(at: path)?.arrayValue?.compactMap { $0["type"]?.stringValue } ?? []
    }

    // MARK: getAtPath

    @Test func readsANestedCard() throws {
        #expect(try config.value(at: ["views", 1, "sections", 0, "cards", 1]) == ["type": "s0-c1"])
    }

    @Test func missingThingsAreNil() throws {
        #expect(try config.value(at: ["views", 0, "cards", 5]) == nil)
        #expect(try config.value(at: ["views", 0, "sidebar", "sections", 0]) == nil)
    }

    @Test func refusesToGoThroughAStrategy() throws {
        #expect(throws: DashboardConfigEditError.insideStrategy(["views", 2])) {
            try config.value(at: ["views", 2, "cards"])
        }
        #expect(throws: DashboardConfigEditError.insideStrategy(["views", 1, "sections", 2])) {
            try config.value(at: ["views", 1, "sections", 2, "cards"])
        }
        #expect(try config.value(at: ["views", 2]) == ["strategy": ["type": "original-states"]])
        let generated = DashboardDocument(raw: ["strategy": ["type": "original-states"]])
        #expect(throws: DashboardConfigEditError.insideStrategy(.root)) { try generated.value(at: ["views"]) }
        #expect(try generated.value(at: .root) == generated.raw)
        #expect(throws: DashboardConfigEditError.insideStrategy(["views", 2])) {
            try config.addingCard(["type": "x"], to: ["views", 2])
        }
    }

    // MARK: setAtPath

    @Test func replacesAnItemAndASlot() throws {
        let result = try config.setting(["type": "new-card"], at: ["views", 0, "cards", 1])
        #expect(try types(result, ["views", 0, "cards"]) == ["v0-c0", "new-card"])
        let header = DashboardDocument(raw: ["views": [["header": ["card": ["type": "old"]]]]])
        #expect(try header.setting(["type": "new"], at: ["views", 0, "header", "card"]).raw
            == ["views": [["header": ["card": ["type": "new"]]]]])
    }

    @Test func refusesToMakeAMissingItem() {
        #expect(throws: DashboardConfigEditError.missingItem(["views", 9])) {
            try config.setting(["type": "x"], at: ["views", 9, "header", "card"])
        }
        #expect(throws: DashboardConfigEditError.missingItem(["views", 0, "cards", 5])) {
            try config.setting(["type": "x"], at: ["views", 0, "cards", 5])
        }
    }

    @Test func makesAMissingHeader() throws {
        let result = try config.setting(["type": "heading"], at: ["views", 0, "header", "card"])
        #expect(try result.value(at: ["views", 0, "header"]) == ["card": ["type": "heading"]])
    }

    @Test func keepsTheOtherBranches() throws {
        let result = try config.setting(["type": "new-card"], at: ["views", 1, "sections", 0, "cards", 0])
        for path in [["views", 1, "sections", 0, "cards", 1], ["views", 1, "sections", 1], ["views", 0]]
            as [DashboardConfigPath]
        {
            #expect(try result.value(at: path) == config.value(at: path))
        }
    }

    // MARK: insertAtPath, appendAtPath

    @Test(arguments: [
        (1, ["v0-c0", "inserted", "v0-c1"]),
        (99, ["v0-c0", "v0-c1", "inserted"]),
        (-1, ["inserted", "v0-c0", "v0-c1"]),
    ])
    func insertsWithinTheList(index: Int, expected: [String]) throws {
        let result = try config.inserting(["type": "inserted"], at: ["views", 0, "cards", .index(index)])
        #expect(try types(result, ["views", 0, "cards"]) == expected)
    }

    @Test func makesAMissingList() throws {
        let empty = DashboardDocument(raw: ["views": [["title": "Empty"]]])
        #expect(try empty.inserting(["type": "first"], at: ["views", 0, "cards", 0]).raw
            == ["views": [["title": "Empty", "cards": [["type": "first"]]]]])
        #expect(try empty.appending(["type": "grid"], to: ["views", 0, "sidebar", "sections"]).raw
            == ["views": [["title": "Empty", "sidebar": ["sections": [["type": "grid"]]]]]])
    }

    @Test func insertingAtAKeySetsIt() throws {
        let path: DashboardConfigPath = ["views", 0, "header", "card"]
        #expect(try config.inserting(["type": "heading"], at: path) == config.setting(["type": "heading"], at: path))
    }

    @Test func appends() throws {
        let result = try config.appending(["type": "appended"], to: ["views", 0, "cards"])
        #expect(try types(result, ["views", 0, "cards"]) == ["v0-c0", "v0-c1", "appended"])
    }

    // MARK: deleteAtPath

    @Test func deletesAnItemAndKeepsAnEmptiedList() throws {
        #expect(try types(config.deleting(["views", 0, "cards", 0]), ["views", 0, "cards"]) == ["v0-c1"])
        let emptied = try config.deleting(["views", 1, "sections", 1, "cards", 0])
        #expect(try emptied.value(at: ["views", 1, "sections", 1]) == ["type": "grid", "cards": []])
    }

    @Test func deletesAKey() throws {
        let header = DashboardDocument(raw: ["views": [["header": ["layout": "start", "card": ["type": "old"]]]]])
        #expect(try header.deleting(["views", 0, "header", "card"]).raw == ["views": [["header": ["layout": "start"]]]])
    }

    @Test func deletingNothingChangesNothing() throws {
        #expect(try config.deleting(["views", 0, "cards", 9]) == config)
        #expect(try config.deleting(.root) == config)
    }

    // MARK: moveAtPath

    @Test(arguments: [(0, 2, ["b", "c", "a"]), (2, 0, ["c", "a", "b"]), (1, 1, ["a", "b", "c"])])
    func movesWithinAList(from: Int, to: Int, expected: [String]) throws {
        let list = DashboardDocument(raw: ["views": [["cards": [["type": "a"], ["type": "b"], ["type": "c"]]]]])
        let cards: DashboardConfigPath = ["views", 0, "cards"]
        let result = try list.moving(cards.appending(.index(from)), to: cards.appending(.index(to)))
        #expect(try types(result, cards) == expected)
    }

    @Test func movesBetweenSections() throws {
        let result = try config.moving(
            ["views", 1, "sections", 0, "cards", 0],
            to: ["views", 1, "sections", 1, "cards", 0]
        )
        #expect(try types(result, ["views", 1, "sections", 0, "cards"]) == ["s0-c1", "s0-c2"])
        #expect(try types(result, ["views", 1, "sections", 1, "cards"]) == ["s0-c0", "s1-c0"])
    }

    @Test func movesIntoTheHeader() throws {
        let result = try config.moving(["views", 0, "cards", 0], to: ["views", 0, "header", "card"])
        #expect(try types(result, ["views", 0, "cards"]) == ["v0-c1"])
        #expect(try result.value(at: ["views", 0, "header"]) == ["card": ["type": "v0-c0"]])
    }

    @Test func movingIntoALaterSiblingFollowsItAsItShifts() throws {
        let sections = DashboardDocument(raw: ["views": [["sections": [
            ["type": "grid", "cards": [["type": "s0-c0"]]],
            ["type": "grid", "cards": [["type": "s1-c0"]]],
            ["type": "grid", "cards": [["type": "s2-c0"]]],
        ]]]])
        let result = try sections.moving(["views", 0, "sections", 0], to: ["views", 0, "sections", 2, "cards", 0])
        #expect(result.raw == ["views": [["sections": [
            ["type": "grid", "cards": [["type": "s1-c0"]]],
            ["type": "grid", "cards": [["type": "grid", "cards": [["type": "s0-c0"]]], ["type": "s2-c0"]]],
        ]]]])
    }

    @Test func refusesImpossibleMoves() {
        let section: DashboardConfigPath = ["views", 1, "sections", 0]
        let inside = section.appending(["cards", 0])
        #expect(throws: DashboardConfigEditError.moveIntoItself(from: section, to: inside)) {
            try config.moving(section, to: inside)
        }
        #expect(throws: DashboardConfigEditError.nothingToMove(["views", 0, "cards", 9])) {
            try config.moving(["views", 0, "cards", 9], to: ["views", 0, "cards", 0])
        }
    }

    @Test func errorsReadAsTheFrontendWritesThem() {
        let errors: [(DashboardConfigEditError, String)] = [
            (.insideStrategy(["views", 2]), "Cannot edit inside a strategy: views/2"),
            (.missingItem(["views", 9]), "Cannot edit missing item: views/9"),
            (
                .moveIntoItself(from: ["views", 0], to: ["views", 0, "cards", 0]),
                "Cannot move views/0 into itself: views/0/cards/0"
            ),
            (.nothingToMove(["views", 0]), "Nothing to move at views/0"),
        ]
        for (error, text) in errors {
            #expect(error.localizedDescription == text)
        }
    }
}
