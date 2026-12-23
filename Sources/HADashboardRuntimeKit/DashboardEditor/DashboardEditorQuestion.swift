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
    /// Only a view of sections takes a section.
    case cannotMoveSection
    /// A dashboard a strategy writes takes no views.
    case cannotMoveViewToStrategy
    /// Whether an automatic section is to become one of cards.
    case convertToManual(DashboardConfigPath)
    /// Whether to leave with edits the server does not have.
    case leave
}
