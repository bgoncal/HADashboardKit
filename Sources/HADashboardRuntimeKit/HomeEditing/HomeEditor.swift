import Foundation

/// The home dashboard's editor (`dialog-edit-home`): what it starts with from what the frontend
/// keeps for everyone under `home`, what the user changes, and what it saves back.
///
/// Everything else kept under `home` (that the notice about the new overview was dismissed, a key
/// a newer frontend added) is saved back as it was, and a setting that is at its default is not
/// written at all, as the frontend leaves it out.
public struct HomeEditor: Equatable, Sendable {
    /// `SUGGESTED_ENTITIES_CAP`: with this many slots of favourites, suggestions never show.
    public static let suggestedEntitiesCap = 8

    /// What was kept under `home` when the editor opened.
    public let config: [String: HADashboardValue]
    public var favoriteEntities: [String]
    public var showsSuggestedEntities: Bool
    public var showsWelcomeMessage: Bool
    /// The row of summaries and shortcuts as it is saved: what was kept until the user changes
    /// something in it, the whole resolved list from then on.
    public private(set) var shortcuts: [HADashboardValue]

    /// What the editor opened with, to tell whether anything changed.
    private let initial: HADashboardValue

    /// - Parameter config: What `frontend/get_system_data` holds under `home`, `null` when
    ///   nothing was saved yet.
    public init(config: HADashboardValue?) {
        let config = config?.objectValue ?? [:]
        self.config = config
        self.favoriteEntities = config["favorite_entities"]?.arrayValue?.compactMap(\.stringValue) ?? []
        self.showsSuggestedEntities = config["hide_suggested_entities"]?.boolValue != true
        self.showsWelcomeMessage = config["hide_welcome_message"]?.boolValue != true
        self.shortcuts = config["shortcuts"]?.arrayValue ?? []
        self.initial = Self.state(favoriteEntities, showsSuggestedEntities, showsWelcomeMessage, shortcuts)
    }

    /// Whether anything differs from what the editor opened with: "Save" waits for it.
    public var isDirty: Bool {
        initial != Self.state(favoriteEntities, showsSuggestedEntities, showsWelcomeMessage, shortcuts)
    }

    private static func state(
        _ favorites: [String],
        _ suggested: Bool,
        _ welcome: Bool,
        _ shortcuts: [HADashboardValue]
    ) -> HADashboardValue {
        [.array(favorites.map { .string($0) }), .bool(suggested), .bool(welcome), .array(shortcuts)]
    }

    /// `computeFavoriteCardsSize`: the slots the favourites take, a camera taking two.
    public var favoriteCardsSize: Int {
        favoriteEntities.reduce(0) { $0 + ($1.hasPrefix("camera.") ? 2 : 1) }
    }

    /// Whether the favourites already fill the section, which leaves no room for suggestions: the
    /// switch is disabled and says why.
    public var favoritesAreFull: Bool {
        favoriteCardsSize >= Self.suggestedEntitiesCap
    }

    /// What is saved under `home` (`_save`).
    public var savedConfig: HADashboardValue {
        var saved = config
        saved["favorite_entities"] = favoriteEntities.isEmpty ? nil : .array(favoriteEntities.map { .string($0) })
        saved["hide_suggested_entities"] = showsSuggestedEntities ? nil : true
        saved["hide_welcome_message"] = showsWelcomeMessage ? nil : true
        saved["shortcuts"] = shortcuts.isEmpty ? nil : .array(shortcuts)
        return .object(saved)
    }

    // MARK: Favourites

    /// Adds an entity at the end, unless it is a favourite already.
    public mutating func addFavorite(_ entityId: String) {
        guard !entityId.isEmpty, !favoriteEntities.contains(entityId) else {
            return
        }
        favoriteEntities.append(entityId)
    }

    public mutating func removeFavorite(at index: Int) {
        guard favoriteEntities.indices.contains(index) else {
            return
        }
        favoriteEntities.remove(at: index)
    }

    public mutating func moveFavorites(fromOffsets source: IndexSet, toOffset destination: Int) {
        favoriteEntities = Self.moved(favoriteEntities, fromOffsets: source, toOffset: destination)
    }

    // MARK: Summaries and shortcuts

    /// `resolveShortcutItems`: the saved list with the built-in summaries it does not mention
    /// appended in their default order, and the summaries that no longer exist, or are listed
    /// twice, dropped.
    public static func resolve(_ saved: [HADashboardValue]) -> [HADashboardValue] {
        var result: [HADashboardValue] = []
        var seen: Set<String> = []
        for item in saved {
            if item["type"]?.stringValue == "summary" {
                let key = item["key"]?.stringValue ?? ""
                guard HomeShortcutSummaryKey(rawValue: key).map({ $0 != .unknown }) == true, !seen.contains(key) else {
                    continue
                }
                seen.insert(key)
            }
            result.append(item)
        }
        for key in HomeShortcutSummaryKey.defaults where !seen.contains(key.rawValue) {
            result.append(["type": "summary", "key": .string(key.rawValue)])
        }
        return result
    }

    /// The saved list as the editor lists it.
    public var resolvedShortcuts: [HADashboardValue] {
        Self.resolve(shortcuts)
    }

    /// The rows of the list, each with its place in ``resolvedShortcuts``. An item the editor has
    /// no row for keeps its place and is saved back as it is.
    public var rows: [(index: Int, shortcut: HomeEditorShortcut)] {
        resolvedShortcuts.enumerated().compactMap { index, item in
            HomeEditorShortcut(item).map { (index, $0) }
        }
    }

    /// The addresses the user's links lead to, which the picker of a new one leaves out.
    public var customPaths: [String] {
        resolvedShortcuts.compactMap { HomeCustomShortcut($0)?.path }
    }

    /// `_summaryToggleChanged`: a summary that shows has no `hidden` at all.
    public mutating func setSummary(_ key: HomeShortcutSummaryKey, isShown: Bool) {
        shortcuts = resolvedShortcuts.map { item in
            guard item["type"]?.stringValue == "summary", item["key"]?.stringValue == key.rawValue,
                  var fields = item.objectValue else {
                return item
            }
            fields["hidden"] = isShown ? nil : true
            return .object(fields)
        }
    }

    /// `_addShortcut`: a link to an address at the end, unless one leads there already.
    public mutating func addShortcut(path: String) {
        guard !path.isEmpty, !customPaths.contains(path) else {
            return
        }
        shortcuts = resolvedShortcuts + [HomeCustomShortcut(path: path).value]
    }

    /// `_editShortcut`'s `saveCallback`: the item at a place is replaced by what its editor made.
    public mutating func replaceShortcut(at index: Int, with shortcut: HomeCustomShortcut) {
        var next = resolvedShortcuts
        guard next.indices.contains(index) else {
            return
        }
        next[index] = shortcut.value
        shortcuts = next
    }

    public mutating func removeShortcut(at index: Int) {
        var next = resolvedShortcuts
        guard next.indices.contains(index) else {
            return
        }
        next.remove(at: index)
        shortcuts = next
    }

    /// Moves rows of ``rows``: an item with no row stays where it is among the others.
    public mutating func moveShortcuts(fromOffsets source: IndexSet, toOffset destination: Int) {
        let resolved = resolvedShortcuts
        let places = rows.map(\.index)
        let order = Self.moved(places, fromOffsets: source, toOffset: destination)
        var next = resolved
        for (place, from) in zip(places, order) {
            next[place] = resolved[from]
        }
        shortcuts = next
    }

    /// `Array.move(fromOffsets:toOffset:)` without SwiftUI.
    static func moved<Element>(_ items: [Element], fromOffsets source: IndexSet, toOffset destination: Int)
        -> [Element] {
        let moving = source.filter(items.indices.contains).map { items[$0] }
        var result: [Element] = []
        for (index, item) in items.enumerated() {
            if index == destination {
                result.append(contentsOf: moving)
            }
            if !source.contains(index) {
                result.append(item)
            }
        }
        if destination >= items.count {
            result.append(contentsOf: moving)
        }
        return result
    }
}
