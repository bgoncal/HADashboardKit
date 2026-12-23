/// What the dashboard editor asks before it does something, or says when it cannot.
public enum DashboardEditorQuestion: Equatable, Sendable {
    /// Whether a section may go with what is in it.
    case deleteSection(DashboardConfigPath)
    /// Whether a view may go with what is in it.
    case deleteView(Int)
    /// What the dashboard is to be called.
    case title
    /// Which position a card is to have.
    case changePosition(DashboardConfigPath)
    /// A view a strategy writes takes no cards.
    case cannotMoveToStrategy
    /// Whether to leave with edits the server does not have.
    case leave
}
