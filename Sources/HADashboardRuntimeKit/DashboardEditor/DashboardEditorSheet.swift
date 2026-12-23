/// What the dashboard editor shows over the dashboard.
public enum DashboardEditorSheet: Equatable, Identifiable, Sendable {
    /// The configuration of a card, a badge or a section.
    case item(DashboardEditorItem)
    /// The settings of a view, `nil` for a new one.
    case view(index: Int?)
    /// Where a card is to be moved to.
    case moveCard(DashboardConfigPath)

    public var id: String {
        switch self {
        case let .item(item): "item/\(item.id)"
        case let .view(index): "view/\(index.map(String.init) ?? "new")"
        case let .moveCard(path): "move/\(path)"
        }
    }
}
