import Foundation

/// What the menu of a dashboard's row offers (the `value`s of the frontend's overflow menu).
public enum ManagedDashboardAction: String, CaseIterable, Sendable {
    case setAsDefault = "set_as_default"
    /// Edit a built-in panel's title, icon and visibility.
    case editPanel = "edit_panel"
    case edit
    case duplicate
    case delete
}
