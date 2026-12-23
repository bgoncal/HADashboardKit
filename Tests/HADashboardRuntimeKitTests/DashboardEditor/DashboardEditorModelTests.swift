import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

@MainActor
struct DashboardEditorModelTests {
    private let store = DashboardEditStoreFake([
        "title": "Home",
        "unknown": ["kept": .null],
        "views": [
            [
                "title": "Rooms", "type": "sections",
                "badges": ["light.a", ["type": "entity", "entity": "light.b"]],
                "sections": [
                    ["type": "grid", "title": "Old", "cards": [
                        ["type": "tile", "entity": "light.a", "mine": 1],
                        ["type": "tile", "entity": "light.b"],
                    ]],
                    ["type": "grid", "cards": []],
                ],
            ],
            ["title": "Cards", "cards": [["type": "tile", "entity": "light.c"]]],
            ["title": "Made", "strategy": ["type": "home"]],
        ],
    ])
    private let other = DashboardEditStoreFake(["views": [["title": "There", "cards": []]]])
    private let model: DashboardEditorModel

    init() async {
        let store = store
        let other = other
        model = DashboardEditorModel(
            urlPath: "mine",
            clipboard: DashboardClipboard(),
            strings: DashboardEditorStrings(),
            store: { $0 == "other" ? other : store }
        )
        await model.session.load(mode: .storage)
    }

    private func path(_ string: String) -> DashboardConfigPath {
        DashboardConfigPath(string: string)
    }

    private func entities(_ path: DashboardConfigPath) throws -> [String] {
        try model.document.value(at: path)?.arrayValue?.map { $0["entity"]?.stringValue ?? "" } ?? []
    }

    // MARK: Menus

    @Test
    func aDeletedCardIsGoneWithoutAskingAndCanComeBack() async throws {
        let before = store.configuration
        model.perform(.delete, at: path("views/0/sections/0/cards/0"))
        #expect(model.question == nil)
        #expect(try entities(path("views/0/sections/0/cards")) == ["light.b"])
        #expect(model.toast?.offersUndo == true)
        #expect(await model.session.settle())
        #expect(store.configuration != before)
        model.undo()
        #expect(model.toast == nil)
        #expect(await model.session.settle())
        #expect(store.configuration == before)
    }

    @Test
    func aBadgeAndAnEmptySectionAreDeletedWithoutAsking() {
        model.perform(.delete, at: path("views/0/badges/0"))
        #expect(model.question == nil)
        #expect(model.document.views[0]["badges"]?.arrayValue?.count == 1)
        model.perform(.delete, at: path("views/0/sections/1"))
        #expect(model.question == nil)
        #expect(model.document.views[0]["sections"]?.arrayValue?.count == 1)
        model.perform(.delete, at: path("views/0/sections/0"))
        #expect(model.question == .deleteSection(path("views/0/sections/0")))
        #expect(model.document.views[0]["sections"]?.arrayValue?.count == 1)
    }

    @Test
    func cuttingCopiesFirstAndPastingPutsItWhereItWasAsked() throws {
        model.perform(.cut, at: path("views/0/sections/0/cards/0"))
        #expect(model.clipboard.card == ["type": "tile", "entity": "light.a", "mine": 1])
        #expect(model.toast?.message == model.strings.cardCut)
        try model.save(#require(model.clipboard.card), as: DashboardEditorItem(
            kind: .card, path: path("views/0/sections/1/cards"), isNew: true
        ))
        #expect(try model.document.value(at: path("views/0/sections/1/cards/0"))?["mine"] == 1)
    }

    @Test
    func editingASectionsOldTitleEditsAHeading() {
        model.perform(.edit, at: path("views/0/sections/0/title"))
        guard case let .item(item) = model.sheet else {
            Issue.record("No editor was opened")
            return
        }
        #expect(item.value?["type"] == "heading")
        // Nothing is changed by looking.
        #expect(model.document.views[0]["sections"]?.arrayValue?.first?["title"] == "Old")
        #expect(!model.session.history.canUndo)
    }

    // MARK: Dragging

    @Test
    func aCardIsDroppedOnAnotherSection() throws {
        let dragged = model.dragged(path("views/0/sections/0/cards/0"))
        #expect(model.drop([dragged], on: .end(ofList: path("views/0/sections/1/cards"))))
        #expect(try entities(path("views/0/sections/0/cards")) == ["light.b"])
        #expect(try entities(path("views/0/sections/1/cards")) == ["light.a"])
        // The dashboard is another one now, so what was dragged from the old one is not taken again.
        #expect(!model.drop([dragged], on: .end(ofList: path("views/0/sections/1/cards"))))
    }

    @Test
    func whatIsNotADragOfThisEditorIsRefused() {
        #expect(!model.drop(["views/0/sections/0/cards/0"], on: .end(ofList: path("views/0/sections/1/cards"))))
        let badge = model.dragged(path("views/0/badges/0"))
        #expect(!model.drop([badge], on: .end(ofList: path("views/0/sections/1/cards"))))
        #expect(!model.session.history.canUndo)
    }

    @Test
    func aDraggedViewStaysOpen() {
        #expect(model.drop([model.dragged(path("views/0"))], on: .item(path("views/2"))))
        #expect(model.document.views.map { $0["title"]?.stringValue } == ["Cards", "Made", "Rooms"])
        #expect(model.session.viewIndex == 2)
    }

    // MARK: Moving to a view

    @Test
    func aCardIsMovedToAnotherDashboardWithoutBeingLost() async throws {
        await model.moveCard(
            path("views/1/cards/0"),
            toView: 0,
            of: (urlPath: "other", document: DashboardDocument(raw: other.configuration))
        )
        #expect(try entities(path("views/1/cards")).isEmpty)
        #expect(other.configuration["views"]?.arrayValue?.first?["cards"]?.arrayValue?.first?["entity"] == "light.c")
        #expect(model.toast?.message == model.strings.moveCardSuccess)
        #expect(model.toast?.offersUndo == false)
    }

    @Test
    func aCardThatCannotBeSavedElsewhereStays() async throws {
        let document = DashboardDocument(raw: other.configuration)
        other.saveError = DashboardEditStoreError.failed("no")
        await model.moveCard(path("views/1/cards/0"), toView: 0, of: (urlPath: "other", document: document))
        #expect(try entities(path("views/1/cards")) == ["light.c"])
        #expect(model.toast?.message == model.strings.moveCardError)
        // Nor is another dashboard overwritten that changed since its views were shown.
        other.saveError = nil
        other.configuration = ["views": [["title": "New", "cards": []]]]
        await model.moveCard(path("views/1/cards/0"), toView: 0, of: (urlPath: "other", document: document))
        #expect(try entities(path("views/1/cards")) == ["light.c"])
        #expect(other.saved.isEmpty)
    }

    @Test
    func aViewThatFillsItselfTakesNoCardAndSaysSoOnceTheSheetIsGone() async {
        model.perform(.moveToView, at: path("views/1/cards/0"))
        model.sheet = nil
        await model.moveCard(path("views/1/cards/0"), toView: 2)
        #expect(model.question == nil)
        model.sheetClosed()
        #expect(model.question == .cannotMoveToStrategy)
        #expect(!model.session.history.canUndo)
    }

    @Test
    func aSectionOnlyMovesToAViewOfSections() async throws {
        await model.moveSection(path("views/0/sections/0"), toView: 1)
        #expect(model.question == .cannotMoveSection)
        #expect(!model.session.history.canUndo)
        let view: HADashboardValue = ["type": "sections", "title": "New", "sections": [["cards": []]]]
        #expect(model.save(view: view, viewIndex: nil) == nil)
        await model.moveSection(path("views/0/sections/0"), toView: 3)
        #expect(try model.document.count(at: path("views/0/sections")) == 1)
        #expect(try model.document.value(at: path("views/3/sections/1"))?["title"] == "Old")
        #expect(model.toast?.message == model.strings.moveSectionSuccess)
    }

    @Test
    func aSectionIsMovedToAnotherDashboardWithoutBeingLost() async throws {
        other.configuration = ["views": [["type": "sections", "sections": []]]]
        await model.moveSection(
            path("views/0/sections/0"),
            toView: 0,
            of: (urlPath: "other", document: DashboardDocument(raw: other.configuration))
        )
        #expect(try model.document.count(at: path("views/0/sections")) == 1)
        #expect(other.configuration["views"]?.arrayValue?.first?["sections"]?.arrayValue?.first?["title"] == "Old")
        #expect(model.toast?.message == model.strings.moveSectionSuccess)
    }

    @Test
    func aViewIsMovedToAnotherDashboardWithoutBeingLost() async throws {
        let view = model.document.views[1]
        await model.moveView(
            at: 1,
            to: (urlPath: "other", document: DashboardDocument(raw: ["strategy": ["type": "home"]]))
        )
        #expect(model.question == .cannotMoveViewToStrategy)
        await model.moveView(at: 1, to: (urlPath: "other", document: DashboardDocument(raw: other.configuration)))
        #expect(model.document.views.map { $0["title"]?.stringValue } == ["Rooms", "Made"])
        #expect(other.configuration["views"]?.arrayValue?.last == view)
        #expect(model.toast?.message == model.strings.moveViewSuccess)
        #expect(model.toast?.offersUndo == false)
    }

    // MARK: Sections and what is over and under them

    @Test
    func anAutomaticSectionIsWrittenOutOnceItsCardsAreKnown() throws {
        let place = path("views/0/sections/1")
        model.perform(.convertToManual, at: place)
        #expect(model.question == .convertToManual(place))
        model.convertToManual(place, as: nil)
        #expect(model.toast?.message == model.strings.convertToManualError)
        #expect(!model.session.history.canUndo)
        model.convertToManual(place, as: ["cards": [["type": "map"]]])
        #expect(try model.document.value(at: place) == ["cards": [["type": "map"]]])
    }

    @Test
    func theHeaderOfAViewKeepsTheRestOfTheView() throws {
        model.save(["layout": "start"], as: .header, ofView: 0)
        model.save(["max_width": 300], as: .footer, ofView: 0)
        let view = model.document.views[0]
        #expect(view["header"] == ["layout": "start"])
        #expect(view["footer"] == ["max_width": 300])
        #expect(view["title"] == "Rooms" && view["sections"]?.arrayValue?.count == 2)
    }

    // MARK: Views

    @Test
    func aViewIsAddedOpenedAndRefusedWhenItsAddressIsTaken() {
        let view: HADashboardValue = ["type": "sections", "title": "Garden", "path": "garden"]
        #expect(model.save(view: view, viewIndex: nil) == nil)
        #expect(model.session.viewIndex == 3)
        #expect(model.document.views.last?["path"] == "garden")
        #expect(model.save(view: view, viewIndex: nil) == model.strings.sameURL)
        #expect(model.document.views.count == 4)
    }

    @Test
    func deletingAViewAsksWhatIsInItAndOpensTheFirst() {
        model.session.openView(1)
        model.perform(.delete, at: path("views/1"))
        #expect(model.question == .deleteView(1))
        #expect(model.deleteViewText(1).contains("Cards"))
        model.confirmDeleteView(1)
        #expect(model.session.viewIndex == 0)
        #expect(model.document.views.count == 2)
    }

    // MARK: Leaving

    @Test
    func leavingWithWhatCouldNotBeSavedAsks() async {
        #expect(await model.canLeave())
        store.saveError = DashboardEditStoreError.failed("no")
        model.setTitle("New")
        #expect(await model.canLeave() == false)
        #expect(model.question == .leave)
        #expect(model.document.title == "New")
        #expect(store.configuration["unknown"] == ["kept": .null])
    }
}
