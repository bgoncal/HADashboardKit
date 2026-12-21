import Foundation

/// The words of a `todo-list` card: `ui.panel.lovelace.cards.todo-list` of the frontend.
public struct TodoListCardStrings {
    public var uncheckedItems = "Active"
    public var noUncheckedItems = "You have no to-do items!"
    public var checkedItems = "Completed"
    public var noStatusItems = "No status"
    public var clearItems = "Remove completed items"
    public var addItem = "Add item"
    public var today = "Today"
    public var reorderItems = "Reorder items"
    public var exitReorderItems = "Exit reorder mode"
    public var deleteItem = "Delete item"
    public var deleteConfirmTitle = "Remove completed items?"
    public var deleteConfirmText: (_ count: Int) -> String = {
        "\($0) \($0 == 1 ? "item" : "items") will be permanently removed from the to-do list."
    }

    public var delete = "Delete"

    public init() {}
}
