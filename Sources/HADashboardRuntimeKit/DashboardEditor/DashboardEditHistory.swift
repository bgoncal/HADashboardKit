import HADashboardKit

/// What was done to a dashboard since editing started, to undo and redo it
/// (`src/common/controllers/undo-redo-controller.ts`).
public struct DashboardEditHistory: Equatable, Sendable {
    /// `UNDO_REDO_STACK_LIMIT`.
    public static let defaultLimit = 75

    /// The dashboard at a moment, with the view that was open, which undoing goes back to.
    public struct Entry: Equatable, Sendable {
        public let document: DashboardDocument
        public let viewIndex: Int

        public init(document: DashboardDocument, viewIndex: Int) {
            self.document = document
            self.viewIndex = viewIndex
        }
    }

    private let limit: Int
    private var undoStack: [Entry] = []
    private var redoStack: [Entry] = []

    public init(limit: Int = Self.defaultLimit) {
        self.limit = limit
    }

    public var canUndo: Bool {
        !undoStack.isEmpty
    }

    public var canRedo: Bool {
        !redoStack.isEmpty
    }

    /// Keeps the dashboard as it was before a change, and forgets what was undone.
    public mutating func commit(_ entry: Entry) {
        if undoStack.count >= limit {
            undoStack.removeFirst(undoStack.count - limit + 1)
        }
        undoStack.append(entry)
        redoStack = []
    }

    /// The dashboard to go back to, `nil` when there is nothing to undo.
    public mutating func undo(current: Entry) -> Entry? {
        guard let entry = undoStack.popLast() else {
            return nil
        }
        redoStack.append(current)
        return entry
    }

    /// The dashboard to go forward to, `nil` when nothing was undone.
    public mutating func redo(current: Entry) -> Entry? {
        guard let entry = redoStack.popLast() else {
            return nil
        }
        undoStack.append(current)
        return entry
    }

    public mutating func reset() {
        undoStack = []
        redoStack = []
    }
}
