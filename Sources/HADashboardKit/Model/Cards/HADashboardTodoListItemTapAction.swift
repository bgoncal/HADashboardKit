import Foundation

/// What a tap on an item of a `todo-list` card does: `item_tap_action` of its configuration.
public enum HADashboardTodoListItemTapAction: String, Equatable, Sendable, CaseIterable {
    /// Opens the item's editor: the frontend's default.
    case edit
    /// Ticks the item off, or back on.
    case toggle
    /// A value this version of the package does not know.
    case unknown
}
