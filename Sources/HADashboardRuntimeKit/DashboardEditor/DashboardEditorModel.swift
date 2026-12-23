import Combine
import Foundation
import HADashboardKit

/// What the dashboard editor does with a dashboard being edited: the menus' actions, dragging, what it
/// asks first and what it says afterwards.
@MainActor
public final class DashboardEditorModel: ObservableObject {
    public let session: DashboardEditSession
    public let clipboard: DashboardClipboard
    public let strings: DashboardEditorStrings
    @Published public var sheet: DashboardEditorSheet? {
        didSet {
            showsSheet = showsSheet || sheet != nil
        }
    }

    @Published public var question: DashboardEditorQuestion?
    @Published public var toast: DashboardEditorToast?

    /// Whether a sheet is up or still on its way out, when nothing can be asked over the dashboard.
    private var showsSheet = false
    private var questionAfterSheet: DashboardEditorQuestion?
    /// Where a dashboard is kept, by its address: a card can be moved to another one.
    private let store: (_ urlPath: String?) -> DashboardEditStore
    private let id = UUID().uuidString
    /// How often the dashboard changed, for a drag from before a change not to be taken as one after.
    private var revision = 0
    private var changes: Set<AnyCancellable> = []

    /// - Parameters:
    ///   - urlPath: the dashboard's address, `nil` for the overview.
    ///   - viewIndex: the view to open on.
    ///   - clipboard: what was copied, shared between the dashboards that are edited.
    ///   - store: where the dashboard at an address is kept.
    public init(
        urlPath: String?,
        viewIndex: Int = 0,
        clipboard: DashboardClipboard,
        strings: DashboardEditorStrings,
        store: @escaping (_ urlPath: String?) -> DashboardEditStore
    ) {
        session = DashboardEditSession(store: store(urlPath), viewIndex: viewIndex)
        self.clipboard = clipboard
        self.strings = strings
        self.store = store
        session.objectWillChange.sink { [weak self] in
            self?.objectWillChange.send()
        }
        .store(in: &changes)
        clipboard.objectWillChange.sink { [weak self] in
            self?.objectWillChange.send()
        }
        .store(in: &changes)
        session.$document.dropFirst().sink { [weak self] _ in
            self?.revision += 1
        }
        .store(in: &changes)
    }

    public var document: DashboardDocument {
        session.document
    }

    // MARK: Actions

    /// Does what a menu offers for the thing at an address.
    ///
    /// - Parameter place: where a card is, which pasting beside it depends on.
    public func perform(
        _ action: DashboardEditAction,
        at path: DashboardConfigPath,
        in place: DashboardEditPlace? = nil
    ) {
        switch action {
        case .edit: edit(path)
        case .moveToView: sheet = .move(path)
        case .moveBack: move(path, by: -1)
        case .moveForward: move(path, by: 1)
        case .changePosition: question = .changePosition(path)
        case .changeColumn: changeColumn(ofCard: path)
        case .convertToManual: question = .convertToManual(path)
        case .duplicate: duplicate(path)
        case .copy: copy(path)
        case .cut: cut(path)
        case .paste: paste(at: path, in: place)
        case .delete: askToDelete(path)
        }
    }

    public func undo() {
        toast = nil
        session.undo()
    }

    public func redo() {
        toast = nil
        session.redo()
    }

    private func edit(_ path: DashboardConfigPath) {
        do {
            let (document, place) = try document.editable(at: path)
            sheet = try .item(DashboardEditorItem(
                kind: place.itemKind ?? .card,
                path: path,
                isNew: false,
                value: document.value(at: place)
            ))
        } catch {
            say(error)
        }
    }

    private func move(_ path: DashboardConfigPath, by step: Int) {
        guard let index = path.index else {
            return
        }
        if path.itemKind == .view {
            moveView(from: index, to: index + step)
        } else {
            attempt { try $0.moving(path, to: path.parent.appending(.index(index + step))) }
        }
    }

    private func duplicate(_ path: DashboardConfigPath) {
        attempt { document in
            path.itemKind == .section ? try document.duplicatingSection(path) : try document.duplicating(path)
        }
    }

    /// The button of `hui-sidebar-view` that sends a card to the other column.
    private func changeColumn(ofCard path: DashboardConfigPath) {
        attempt { document in
            try document.updating(path.appending("view_layout")) { layout in
                var layout = layout?.objectValue ?? [:]
                layout["position"] = layout["position"]?.stringValue == "sidebar" ? "main" : "sidebar"
                return .object(layout)
            }
        }
    }

    // MARK: Clipboard

    private func copy(_ path: DashboardConfigPath) {
        guard let kind = store(copyOf: path) else {
            return
        }
        say(kind, card: strings.cardCopied, badge: strings.badgeCopied, section: strings.sectionCopied)
    }

    private func cut(_ path: DashboardConfigPath) {
        guard let kind = store(copyOf: path), delete(path) else {
            return
        }
        say(kind, card: strings.cardCut, badge: strings.badgeCut, section: strings.sectionCut, offersUndo: true)
    }

    /// Copies what is at an address, and answers what it was.
    private func store(copyOf path: DashboardConfigPath) -> DashboardItemKind? {
        do {
            let (document, place) = try document.editable(at: path)
            guard let kind = place.itemKind, let value = try document.value(at: place) else {
                throw DashboardConfigEditError.missingItem(path)
            }
            clipboard.copy(value, kind: kind)
            return kind
        } catch {
            say(error)
            return nil
        }
    }

    private func paste(at path: DashboardConfigPath, in place: DashboardEditPlace?) {
        guard let kind = path.itemKind, let value = clipboard[kind] else {
            return
        }
        let failure = switch kind {
        case .badge: strings.badgePasteError
        case .section: strings.sectionPasteError
        case .card, .view: strings.cardPasteError
        }
        let done = attempt(failure: failure) { document in
            try document.pasting(
                value,
                at: path,
                replacing: place == .panel,
                adoptingLayout: place == .sidebarView
            )
        }
        if done, place == .panel {
            toast = DashboardEditorToast(message: strings.cardReplaced, offersUndo: true)
        }
    }

    // MARK: Deleting

    private func askToDelete(_ path: DashboardConfigPath) {
        // The title of a section is deleted as the card it is drawn as.
        switch (try? document.editable(at: path).path)?.itemKind {
        case .section:
            let section = try? document.value(at: path)
            let hasContent = section?["strategy"] == nil && ["cards", "badges", "sections"].contains { key in
                section?[key]?.arrayValue?.isEmpty == false
            }
            if hasContent {
                question = .deleteSection(path)
            } else {
                confirmDelete(path)
            }
        case .view:
            question = path.index.map { .deleteView($0) }
        case .badge, .card, .none:
            // The frontend deletes these without asking and offers to undo it.
            confirmDelete(path)
        }
    }

    /// Deletes a card, a badge or a section, once the user agreed where that is asked.
    public func confirmDelete(_ path: DashboardConfigPath) {
        guard delete(path) else {
            return
        }
        toast = DashboardEditorToast(message: strings.successfullyDeleted, offersUndo: true)
    }

    private func delete(_ path: DashboardConfigPath) -> Bool {
        attempt(failure: strings.deletingFailed) { document in
            let (document, place) = try document.editable(at: path)
            return try document.deleting(place)
        }
    }

    // MARK: Adding

    /// Opens the editor of a new card for a list of cards, or for the only card of a header or footer.
    public func addCard(to path: DashboardConfigPath) {
        sheet = .item(DashboardEditorItem(kind: .card, path: path, isNew: true))
    }

    public func addBadge(toView index: Int) {
        sheet = .item(DashboardEditorItem(
            kind: .badge,
            path: DashboardConfigPath.view(index).appending("badges"),
            isNew: true
        ))
    }

    /// The card with the greeting a view of sections starts with (`hui-view-header`).
    public func addTitle(toView index: Int) {
        let card: HADashboardValue = [
            "type": "markdown", "text_only": true, "content": .string(strings.defaultTitle),
        ]
        attempt { try $0.setting(card, at: DashboardConfigPath.view(index).appending(["header", "card"])) }
    }

    /// The "Manual section" of `hui-dialog-create-section`.
    public func addSection(toView index: Int) {
        let section = DashboardDocument.defaultSection(heading: strings.defaultSectionTitle)
        attempt { try $0.addingSection(section, to: .view(index)) }
    }

    /// The "Paste section" of `hui-dialog-create-section`.
    public func pasteSection(toView index: Int) {
        guard let section = clipboard.section else {
            return
        }
        attempt(failure: strings.sectionPasteError) { try $0.addingSection(section, to: .view(index)) }
    }

    /// Stores what was written for a card, a badge or a section.
    public func save(_ value: HADashboardValue, as item: DashboardEditorItem) {
        attempt { document in
            guard item.isNew else {
                let (document, place) = try document.editable(at: item.path)
                return try document.setting(value, at: place)
            }
            switch item.kind {
            case .card: return try document.addingCard(value, at: item.path)
            case .badge, .section, .view: return try document.appending(value, to: item.path)
            }
        }
    }

    /// Stores the settings of what is over or under the sections of a view.
    public func save(_ value: HADashboardValue, as part: DashboardViewPart, ofView index: Int) {
        attempt { try $0.setting(value, at: DashboardConfigPath.view(index).appending(.key(part.rawValue))) }
    }

    // MARK: Views and the dashboard

    /// Stores a view's configuration, or adds a view and opens it.
    ///
    /// - Parameter index: which view, `nil` for a new one.
    /// - Returns: why not, when it cannot be.
    public func save(view: HADashboardValue, viewIndex index: Int?) -> String? {
        do {
            toast = nil
            if let index {
                try session.apply { try $0.replacingView(at: index, with: view) }
            } else {
                try session.apply(viewIndex: document.views.count) { try $0.addingView(view) }
            }
            return nil
        } catch DashboardConfigEditError.sameViewPath {
            return strings.sameURL
        } catch {
            return strings.failedToApply(error.localizedDescription)
        }
    }

    /// Deletes a view, once the user agreed, and opens the first one as the frontend does.
    public func confirmDeleteView(_ index: Int) {
        let done = attempt(viewIndex: 0, failure: strings.deletingFailed) { try $0.deletingView(at: index) }
        if done {
            toast = DashboardEditorToast(message: strings.successfullyDeleted, offersUndo: true)
        }
    }

    /// What deleting a view is asked with.
    public func deleteViewText(_ index: Int) -> String {
        let view = document.views.indices.contains(index) ? document.views[index] : .null
        let content: DashboardItemKind? = if view["sections"]?.arrayValue?.isEmpty == false {
            .section
        } else if view["cards"]?.arrayValue?.isEmpty == false {
            .card
        } else {
            nil
        }
        guard let name = view["title"]?.stringValue, !name.isEmpty else {
            return strings.deleteUnnamedView(content)
        }
        return strings.deleteNamedView(name, content)
    }

    public func moveView(from: Int, to: Int) {
        let index = DashboardDocument.index(session.viewIndex, afterMovingFrom: from, to: to)
        attempt(viewIndex: index) { try $0.movingView(from: from, to: to) }
    }

    public func setTitle(_ title: String) {
        attempt { try $0.settingTitle(title) }
    }

    // MARK: Moving to another view

    /// Gives a card the position the user typed, the first being 1.
    public func changePosition(ofCard path: DashboardConfigPath, to position: String) {
        guard let position = Int(position.trimmingCharacters(in: .whitespaces)) else {
            return
        }
        attempt { try $0.movingCard(path, toIndex: position - 1) }
    }

    /// Another dashboard: its address, and what was read of it when the user chose in it.
    public typealias OtherDashboard = (urlPath: String?, document: DashboardDocument)

    /// Moves a card to a view of a dashboard. One that goes to another dashboard is saved there first
    /// and only then deleted here, so it is never in neither.
    ///
    /// - Parameter dashboard: the other dashboard, `nil` for the one being edited.
    public func moveCard(
        _ path: DashboardConfigPath,
        toView index: Int,
        of dashboard: OtherDashboard? = nil
    ) async {
        let target = dashboard?.document ?? document
        guard target.views.indices.contains(index), target.views[index]["strategy"] == nil else {
            ask(.cannotMoveToStrategy)
            return
        }
        guard let dashboard else {
            if attempt({ try $0.movingCard(path, to: .view(index)) }) {
                toast = DashboardEditorToast(message: strings.moveCardSuccess, offersUndo: true)
            }
            return
        }
        let isMoved = await move(path, to: dashboard) { try $0.addingCard($1, to: .view(index)) }
        toast = DashboardEditorToast(message: isMoved ? strings.moveCardSuccess : strings.moveCardError)
    }

    /// Moves a section to the end of a view of sections (`_moveSection` of the section's dialog), in
    /// the way of `moveCard`.
    public func moveSection(
        _ path: DashboardConfigPath,
        toView index: Int,
        of dashboard: OtherDashboard? = nil
    ) async {
        let target = dashboard?.document ?? document
        guard target.viewType(at: index) == .sections, target.views[index]["strategy"] == nil else {
            ask(.cannotMoveSection)
            return
        }
        guard let dashboard else {
            if attempt({ try $0.movingSection(path, toView: index) }) {
                toast = DashboardEditorToast(message: strings.moveSectionSuccess, offersUndo: true)
            }
            return
        }
        let isMoved = await move(path, to: dashboard) { try $0.addingSection($1, to: .view(index)) }
        toast = DashboardEditorToast(message: isMoved ? strings.moveSectionSuccess : strings.moveSectionError)
    }

    /// Moves a view to the end of another dashboard's (`moveViewToDashboard`), in the way of
    /// `moveCard`; the first view of this one is opened.
    public func moveView(at index: Int, to dashboard: OtherDashboard) async {
        guard !dashboard.document.isMadeByStrategy else {
            ask(.cannotMoveViewToStrategy)
            return
        }
        let isMoved = await move(.view(index), to: dashboard) { try $0.addingView($1, tolerantPath: true) }
        toast = DashboardEditorToast(message: isMoved ? strings.moveViewSuccess : strings.moveViewError)
    }

    /// Saves something in another dashboard and then deletes it here. Undoing that here would not take
    /// it out of the other dashboard, so it is not offered.
    private func move(
        _ path: DashboardConfigPath,
        to dashboard: OtherDashboard,
        adding: (DashboardDocument, HADashboardValue) throws -> DashboardDocument
    ) async -> Bool {
        do {
            guard let value = try document.value(at: path) else {
                throw DashboardConfigEditError.nothingToMove(path)
            }
            let other = store(dashboard.urlPath)
            guard try await other.read() == dashboard.document.raw else {
                throw DashboardEditStoreError.failed(nil)
            }
            try await other.save(adding(dashboard.document, value).raw)
            // Only what was moved goes, should the dashboard have changed meanwhile.
            guard try document.value(at: path) == value else {
                throw DashboardConfigEditError.missingItem(path)
            }
            return path.itemKind == .view
                ? attempt(viewIndex: 0) { try $0.deleting(path) }
                : delete(path)
        } catch {
            return false
        }
    }

    // MARK: Automatic sections

    /// Writes an automatic section as the cards its strategy makes of it now
    /// (`_convertToManual` of `hui-section`).
    ///
    /// - Parameter section: the section with its cards written, `nil` when they are not known.
    public func convertToManual(_ path: DashboardConfigPath, as section: HADashboardValue?) {
        guard let section, section["strategy"] == nil else {
            toast = DashboardEditorToast(message: strings.convertToManualError)
            return
        }
        attempt(failure: strings.convertToManualError) { try $0.setting(section, at: path) }
    }

    // MARK: Dragging

    /// What is dragged when the thing at an address is.
    public func dragged(_ path: DashboardConfigPath) -> String {
        DashboardDragPayload(path: path, token: dragToken).string
    }

    /// Moves what was dropped to where it was.
    ///
    /// - Returns: whether it was something that can be there.
    @discardableResult
    public func drop(_ dropped: [String], on target: DashboardEditorDropTarget) -> Bool {
        let payloads = dropped.lazy.compactMap { DashboardDragPayload(string: $0, token: self.dragToken) }
        guard let path = payloads.first?.path, let kind = path.itemKind else {
            return false
        }
        switch target {
        case let .item(place):
            // A section dropped on a card of another one is dropped on that section.
            guard let place = place.closest(kind), let index = place.index else {
                return false
            }
            if kind == .view, let from = path.index {
                moveView(from: from, to: index)
                return true
            }
            return attempt { try $0.moving(path, to: place) }
        case let .end(list):
            guard list.itemKind == kind, let end = try? document.count(at: list) else {
                return false
            }
            return attempt { try $0.moving(path, to: list.appending(.index(path.parent == list ? end - 1 : end))) }
        case let .newSection(view):
            switch kind {
            case .card:
                return attempt {
                    try $0.movingCardToNewSection(path, view: view, defaultHeading: strings.defaultSectionTitle)
                }
            case .section:
                return drop(dropped, on: .end(ofList: view.appending("sections")))
            case .badge, .view:
                return false
            }
        }
    }

    private var dragToken: String {
        "\(id)-\(revision)"
    }

    // MARK: Asking

    /// Asks once the sheet it is asked from is gone.
    public func ask(_ question: DashboardEditorQuestion) {
        if showsSheet {
            questionAfterSheet = question
        } else {
            self.question = question
        }
    }

    /// The sheet is gone.
    public func sheetClosed() {
        showsSheet = false
        if let next = questionAfterSheet {
            questionAfterSheet = nil
            question = next
        }
    }

    // MARK: Leaving

    /// Whether the editor can be left: the server has everything. Asks when it does not.
    public func canLeave() async -> Bool {
        if await session.settle() {
            return true
        }
        question = .leave
        return false
    }

    // MARK: Steps

    @discardableResult
    private func attempt(
        viewIndex: Int? = nil,
        failure: String? = nil,
        _ edit: (DashboardDocument) throws -> DashboardDocument
    ) -> Bool {
        toast = nil
        do {
            try session.apply(viewIndex: viewIndex, edit)
            return true
        } catch {
            if let failure {
                toast = DashboardEditorToast(message: failure)
            } else {
                say(error)
            }
            return false
        }
    }

    private func say(_ error: Error) {
        toast = DashboardEditorToast(message: strings.failedToApply(error.localizedDescription))
    }

    private func say(
        _ kind: DashboardItemKind,
        card: String,
        badge: String,
        section: String,
        offersUndo: Bool = false
    ) {
        let message = switch kind {
        case .card, .view: card
        case .badge: badge
        case .section: section
        }
        toast = DashboardEditorToast(message: message, offersUndo: offersUndo)
    }
}
