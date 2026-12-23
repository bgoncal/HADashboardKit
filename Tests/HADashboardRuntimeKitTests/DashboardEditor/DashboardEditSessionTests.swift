import HADashboardKit
import HADashboardRuntimeKit
import Testing

/// `lovelace/config/save` replaces the whole dashboard: what is written, and what is not.
@MainActor
struct DashboardEditSessionTests {
    private static let original: HADashboardValue = [
        "title": "Mine", "views": [["title": "One", "cards": []], ["title": "Two", "cards": []]],
    ]
    private static let theirs: HADashboardValue = ["title": "Theirs", "views": []]

    private func opened(_ store: DashboardEditStoreFake, viewIndex: Int = 0) async -> DashboardEditSession {
        let session = DashboardEditSession(store: store, viewIndex: viewIndex)
        await session.load()
        return session
    }

    private func rename(_ session: DashboardEditSession, to title: String) throws {
        try session.apply { try $0.settingTitle(title) }
    }

    @Test func openingSavesNothing() async {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store, viewIndex: 1)
        #expect(session.phase == .ready)
        #expect(session.viewIndex == 1)
        #expect(await session.settle())
        #expect(store.saved.isEmpty)
    }

    @Test func whatCannotBeEditedSaysWhy() async {
        let strategy: HADashboardValue = ["strategy": ["type": "home"]]
        #expect(await opened(DashboardEditStoreFake(strategy)).phase == .madeByStrategy(strategy))

        let yaml = DashboardEditSession(store: DashboardEditStoreFake(Self.original))
        await yaml.load(mode: .yaml)
        #expect(yaml.phase == .yaml)

        let missing = DashboardEditStoreFake(.null)
        missing.readError = DashboardEditStoreError.notStored
        #expect(await opened(missing).phase == .madeByStrategy(["strategy": ["type": "original-states"]]))

        let failing = DashboardEditStoreFake(.null)
        failing.readError = DashboardEditStoreError.failed("offline")
        #expect(await opened(failing).phase == .failed("offline"))
    }

    @Test func anEditIsShownAtOnceAndSaved() async throws {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        try rename(session, to: "New")
        #expect(session.document.title == "New")
        #expect(session.hasUnsavedEdits)
        #expect(await session.settle())
        #expect(session.saveState == .saved)
        #expect(store.saved == [session.document.raw])
    }

    @Test func anEditThatChangesNothingIsNotSaved() async throws {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        try rename(session, to: "Mine")
        #expect(await session.settle())
        #expect(!session.history.canUndo)
        #expect(store.saved.isEmpty)
    }

    @Test func editsMadeWhileSavingAreSavedAfter() async throws {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        store.whileSaving = {
            store.whileSaving = nil
            try? session.apply { try $0.settingTitle("Second") }
        }
        try rename(session, to: "First")
        #expect(await session.settle())
        #expect(store.saved.map { $0["title"]?.stringValue } == ["First", "Second"])
    }

    @Test func undoAndRedoAreSavedAndGoBackToTheirView() async throws {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        try session.apply(viewIndex: 2) { try $0.addingView(["title": "Three"]) }
        #expect(session.viewIndex == 2)
        session.undo()
        #expect(session.document.raw == Self.original)
        #expect(session.viewIndex == 0)
        #expect(await session.settle())
        #expect(store.configuration == Self.original)
        session.redo()
        #expect(session.viewIndex == 2)
        #expect(await session.settle())
        #expect(store.configuration["views"]?.arrayValue?.count == 3)
    }

    @Test func aFailedSaveKeepsTheEditsAndIsTriedAgain() async throws {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        store.saveError = DashboardEditStoreError.failed("disk full")
        try rename(session, to: "New")
        #expect(await !session.settle())
        #expect(session.saveState == .failed("disk full"))
        #expect(session.document.title == "New")
        #expect(store.configuration == Self.original)

        store.saveError = nil
        session.retry()
        #expect(await session.settle())
        #expect(store.configuration["title"] == "New")
    }

    @Test func aSaveWhoseAnswerWasLostIsNotTakenForSomebodyElses() async throws {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        store.losesAnswer = true
        try rename(session, to: "New")
        #expect(await !session.settle())
        store.losesAnswer = false
        session.retry()
        #expect(await session.settle())
        #expect(session.saveState == .saved)
    }

    @Test func anEditAfterALostAnswerFindsTheEarlierOneAsOurs() async throws {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        store.losesAnswer = true
        try rename(session, to: "First")
        #expect(await !session.settle())
        try rename(session, to: "Second")
        #expect(await !session.settle())
        #expect(session.saveState != .changedElsewhere)
        store.losesAnswer = false
        try rename(session, to: "Third")
        #expect(await session.settle())
        #expect(session.saveState == .saved)
        #expect(store.configuration["title"] == "Third")
    }

    @Test func theEventOfASaveWhoseAnswerWasLostIsNotAChange() async throws {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        store.losesAnswer = true
        try rename(session, to: "New")
        #expect(await !session.settle())
        await session.dashboardChanged()
        #expect(session.saveState == .saved)
        #expect(!session.hasUnsavedEdits)
    }

    @Test func aChangeAfterALostAnswerIsStillSomebodyElses() async throws {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        store.losesAnswer = true
        try rename(session, to: "New")
        #expect(await !session.settle())
        store.losesAnswer = false
        store.configuration = Self.theirs
        try rename(session, to: "Newer")
        #expect(await !session.settle())
        #expect(session.saveState == .changedElsewhere)
        #expect(store.configuration == Self.theirs)
    }

    @Test func nothingIsWrittenOverWhatSomebodyElseSaved() async throws {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        store.configuration = Self.theirs
        try rename(session, to: "New")
        #expect(await !session.settle())
        #expect(session.saveState == .changedElsewhere)
        try rename(session, to: "Newer")
        #expect(await !session.settle())
        #expect(store.saved.isEmpty)

        await session.overwrite()
        #expect(await session.settle())
        #expect(store.configuration["title"] == "Newer")
    }

    @Test func theirChangeCanBeTakenInstead() async throws {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        store.configuration = Self.theirs
        await session.dashboardChanged()
        #expect(session.saveState == .changedElsewhere)
        try rename(session, to: "New")
        await session.discardEdits()
        #expect(session.document.raw == Self.theirs)
        #expect(session.saveState == .saved)
        #expect(!session.history.canUndo)
        #expect(await session.settle())
        #expect(store.saved.isEmpty)
    }

    // MARK: The whole configuration

    @Test func anotherConfigurationIsAnEditThatCanBeUndone() async {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        await session.replace(with: Self.theirs)
        #expect(store.saved == [Self.theirs])
        #expect(session.saveState == .saved)
        #expect(session.document.raw == Self.theirs)
        session.undo()
        #expect(await session.settle())
        #expect(store.configuration == Self.original)
    }

    @Test func aConfigurationThatIsNotTakenIsTriedAgain() async {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        store.saveError = DashboardEditStoreError.failed("disk full")
        await session.replace(with: Self.theirs)
        #expect(session.saveState == .failed("disk full"))
        store.saveError = nil
        await session.replace(with: Self.theirs)
        #expect(session.saveState == .saved)
        #expect(store.configuration == Self.theirs)
    }

    @Test func aConfigurationIsNotWrittenOverSomebodyElses() async {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        store.configuration = Self.theirs
        await session.replace(with: ["views": [["title": "Mine"]]])
        #expect(session.saveState == .changedElsewhere)
        #expect(store.saved.isEmpty)
    }

    @Test func aStrategyWrittenByHandEndsTheEditing() async {
        let strategy: HADashboardValue = ["strategy": ["type": "home"]]
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        await session.replace(with: strategy)
        #expect(store.configuration == strategy)
        #expect(session.phase == .madeByStrategy(strategy))
    }

    @Test func aDashboardIsForgottenOnlyWhenItIsStillTheOneThatWasRead() async {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        store.saveError = DashboardEditStoreError.failed("disk full")
        await session.reset()
        #expect(session.saveState == .failed("disk full"))
        #expect(!store.isDeleted)

        store.saveError = nil
        store.configuration = Self.theirs
        await session.reset()
        #expect(session.saveState == .changedElsewhere)
        #expect(!store.isDeleted)

        store.configuration = Self.original
        let other = await opened(store)
        await other.reset()
        #expect(store.isDeleted)
        #expect(store.saved.isEmpty)
        #expect(other.phase == .madeByStrategy(["strategy": ["type": "original-states"]]))
    }

    @Test func theEventOfOnesOwnSaveIsNotAChange() async throws {
        let store = DashboardEditStoreFake(Self.original)
        let session = await opened(store)
        try rename(session, to: "New")
        await session.dashboardChanged()
        #expect(await session.settle())
        await session.dashboardChanged()
        #expect(session.saveState == .saved)
    }
}
