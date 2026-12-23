import HADashboardKit
@testable import HADashboardRuntimeKit
import Testing

@Suite("Dashboard editor: undo, redo and the clipboard")
struct DashboardEditHistoryTests {
    private func entry(_ number: Int) -> DashboardEditHistory.Entry {
        .init(document: DashboardDocument(raw: ["title": .string(String(number))]), viewIndex: number)
    }

    @Test func undoesAndRedoes() {
        var history = DashboardEditHistory()
        #expect(!history.canUndo && !history.canRedo)
        #expect(history.undo(current: entry(0)) == nil)
        history.commit(entry(0))
        history.commit(entry(1))
        #expect(history.undo(current: entry(2)) == entry(1))
        #expect(history.undo(current: entry(1)) == entry(0))
        #expect(!history.canUndo && history.canRedo)
        #expect(history.redo(current: entry(0)) == entry(1))
        #expect(history.redo(current: entry(1)) == entry(2))
        #expect(history.redo(current: entry(2)) == nil)
    }

    @Test func aNewChangeForgetsWhatWasUndone() {
        var history = DashboardEditHistory()
        history.commit(entry(0))
        _ = history.undo(current: entry(1))
        history.commit(entry(0))
        #expect(!history.canRedo && history.canUndo)
        history.reset()
        #expect(!history.canUndo)
    }

    @Test func keepsTheLastSeventyFive() {
        #expect(DashboardEditHistory.defaultLimit == 75)
        var history = DashboardEditHistory(limit: 2)
        (0 ..< 4).forEach { history.commit(entry($0)) }
        #expect(history.undo(current: entry(4)) == entry(3))
        #expect(history.undo(current: entry(3)) == entry(2))
        #expect(!history.canUndo)
    }

    @MainActor
    @Test func theClipboardKeepsOneOfEachKind() {
        let clipboard = DashboardClipboard()
        clipboard.copy(["type": "tile"], kind: .card)
        clipboard.copy("sensor.a", kind: .badge)
        clipboard.copy(["title": "A view"], kind: .view)
        #expect(clipboard[.card] == ["type": "tile"])
        #expect(clipboard[.badge] == "sensor.a")
        #expect(clipboard[.section] == nil)
        #expect(clipboard[.view] == nil)
        clipboard.copy(["type": "button"], kind: .card)
        #expect(clipboard.card == ["type": "button"])
    }
}
