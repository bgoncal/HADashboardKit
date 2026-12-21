import Foundation

/// The order a `todo-list` card puts its items in: `display_order` of its configuration, the
/// frontend's `TodoSortMode`.
public enum HADashboardTodoListDisplayOrder: String, Equatable, Sendable, CaseIterable {
    /// The list's own order, which can be changed by dragging.
    case none
    case alphaAsc = "alpha_asc"
    case alphaDesc = "alpha_desc"
    case duedateAsc = "duedate_asc"
    case duedateDesc = "duedate_desc"
    /// A value this version of the package does not know.
    case unknown
}
