/// What can be done with something of a dashboard being edited, in the order menus list it.
public enum DashboardEditAction: String, CaseIterable, Sendable {
    case edit
    case moveToView
    case moveBack
    case moveForward
    case changePosition
    /// From the main column of a sidebar view to its sidebar, or back.
    case changeColumn
    /// An automatic section becomes the cards it shows.
    case convertToManual
    case duplicate
    case copy
    case cut
    case paste
    case delete
}
