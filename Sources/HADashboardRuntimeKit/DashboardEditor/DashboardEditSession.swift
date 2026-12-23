import Combine
import HADashboardKit

/// A dashboard while it is being edited: what it is now, what was done to it, and whether the server
/// has it (the edit mode of `hui-root` with `lovelace-panel`'s `saveConfig`).
///
/// Every edit is shown at once and saved at once, one save after the other, as in the frontend.
/// `lovelace/config/save` replaces the whole dashboard, so before each save the server is asked for what
/// it has: when that is not what was last read or saved here, nothing is written and the user is asked.
@MainActor
public final class DashboardEditSession: ObservableObject {
    @Published public private(set) var phase = DashboardEditPhase.loading
    @Published public private(set) var document = DashboardDocument(raw: .object([:]))
    @Published public private(set) var history = DashboardEditHistory()
    @Published public private(set) var saveState = DashboardEditSaveState.saved
    /// The view that is open.
    @Published public private(set) var viewIndex: Int

    private let store: DashboardEditStore
    /// What the server has, as far as is known here.
    private var stored: HADashboardValue = .null
    /// What was last sent, which the server may have although its answer never came.
    private var sent: HADashboardValue?
    private var saver: Task<Void, Never>?
    /// The server said the dashboard changed while a save was under way, which may be that save.
    private var needsCheck = false

    /// - Parameter viewIndex: the view to open on.
    public init(store: DashboardEditStore, viewIndex: Int = 0) {
        self.store = store
        self.viewIndex = viewIndex
    }

    /// Whether anything was changed that the server does not have.
    public var hasUnsavedEdits: Bool {
        phase == .ready && document.raw != stored
    }

    /// Reads the dashboard, forgetting whatever was edited.
    ///
    /// - Parameter mode: how the server keeps it.
    public func load(mode: DashboardConfigMode = .storage) async {
        guard mode != .yaml else {
            phase = .yaml
            return
        }
        do {
            try await open(store.read())
        } catch DashboardEditStoreError.notStored {
            // `lovelace-panel`'s `DEFAULT_STRATEGY`: what the overview is until something is stored.
            phase = .madeByStrategy(["strategy": ["type": "original-states"]])
        } catch {
            phase = .failed(DashboardEditStoreError.message(of: error))
        }
    }

    // MARK: Editing

    /// Does an edit and saves it.
    ///
    /// - Parameter viewIndex: the view to be on afterwards, when it is another one.
    public func apply(
        viewIndex newIndex: Int? = nil,
        _ edit: (DashboardDocument) throws -> DashboardDocument
    ) throws {
        guard phase == .ready else {
            return
        }
        let edited = try edit(document)
        guard edited != document else {
            return
        }
        history.commit(DashboardEditHistory.Entry(document: document, viewIndex: viewIndex))
        document = edited
        openView(newIndex ?? viewIndex)
        save()
    }

    /// Puts another configuration in the place of the whole dashboard, and waits until the server has it
    /// or says that it does not take it.
    ///
    /// One that names a strategy is no longer edited here once it is saved.
    public func replace(with configuration: HADashboardValue) async {
        guard phase == .ready else {
            return
        }
        try? apply { _ in DashboardDocument(raw: configuration) }
        // The same again, after it could not be saved.
        if hasUnsavedEdits {
            retry()
        }
        if await settle(), document.isMadeByStrategy {
            phase = .madeByStrategy(document.raw)
        }
    }

    public func undo() {
        guard let entry = history.undo(current: current) else {
            return
        }
        goTo(entry)
    }

    public func redo() {
        guard let entry = history.redo(current: current) else {
            return
        }
        goTo(entry)
    }

    /// Opens a view, or the last one when there are not as many.
    public func openView(_ index: Int) {
        viewIndex = max(0, min(index, document.views.count - 1))
    }

    // MARK: Saving

    /// Saves again what could not be.
    public func retry() {
        save()
    }

    /// Waits for what is being saved, and answers whether the server has everything.
    public func settle() async -> Bool {
        while let saver {
            await saver.value
        }
        return !hasUnsavedEdits
    }

    /// The server says the dashboard was saved, here or by somebody else.
    public func dashboardChanged() async {
        guard phase == .ready, saveState != .changedElsewhere else {
            return
        }
        guard saver == nil else {
            needsCheck = true
            return
        }
        guard let current = try? await store.read(), saver == nil, current != stored else {
            return
        }
        guard current == sent else {
            saveState = .changedElsewhere
            return
        }
        stored = current
        if !hasUnsavedEdits {
            saveState = .saved
        }
    }

    /// Takes the dashboard as somebody else left it, without what was edited here.
    public func discardEdits() async {
        do {
            try await open(store.read())
        } catch {
            saveState = .failed(DashboardEditStoreError.message(of: error))
        }
    }

    /// Keeps what was edited here, in the place of what somebody else saved.
    public func overwrite() async {
        do {
            stored = try await store.read()
            saveState = .saved
            save()
        } catch {
            saveState = .failed(DashboardEditStoreError.message(of: error))
        }
    }

    /// Forgets the whole configuration (`lovelace/config/delete`), and with it what was edited. As with
    /// a save, not when somebody else changed it meanwhile.
    public func reset() async {
        _ = await settle()
        guard phase == .ready, saveState != .changedElsewhere else {
            return
        }
        do {
            let current = try await store.read()
            guard current == stored || current == sent else {
                saveState = .changedElsewhere
                return
            }
            try await store.delete()
        } catch {
            saveState = .failed(DashboardEditStoreError.message(of: error))
            return
        }
        history.reset()
        saveState = .saved
        await load()
    }

    // MARK: Steps

    private var current: DashboardEditHistory.Entry {
        DashboardEditHistory.Entry(document: document, viewIndex: viewIndex)
    }

    private func goTo(_ entry: DashboardEditHistory.Entry) {
        document = entry.document
        openView(entry.viewIndex)
        save()
    }

    private func open(_ configuration: HADashboardValue) {
        stored = configuration
        sent = nil
        history.reset()
        saveState = .saved
        document = DashboardDocument(raw: configuration)
        openView(viewIndex)
        phase = document.isMadeByStrategy ? .madeByStrategy(configuration) : .ready
    }

    private func save() {
        guard saver == nil, saveState != .changedElsewhere else {
            return
        }
        saver = Task { [weak self] in
            await self?.saveUntilStored()
        }
    }

    /// Saves until the server has the dashboard as it is, which it may no longer be by the time one
    /// save is done.
    private func saveUntilStored() async {
        saveState = await storeEdits()
        saver = nil
        if needsCheck {
            needsCheck = false
            await dashboardChanged()
        }
    }

    private func storeEdits() async -> DashboardEditSaveState {
        while document.raw != stored {
            saveState = .saving
            let configuration = document.raw
            do {
                let current = try await store.read()
                // A save whose answer was lost may well have been done.
                if current != configuration {
                    guard current == stored || current == sent else {
                        return .changedElsewhere
                    }
                    stored = current
                    sent = configuration
                    try await store.save(configuration)
                }
                stored = configuration
            } catch {
                return .failed(DashboardEditStoreError.message(of: error))
            }
        }
        return .saved
    }
}
