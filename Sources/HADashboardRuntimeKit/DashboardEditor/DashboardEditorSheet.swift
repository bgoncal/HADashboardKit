/// What the dashboard editor shows over the dashboard.
public enum DashboardEditorSheet: Equatable, Identifiable, Sendable {
    /// The configuration of a card, a badge or a section.
    case item(DashboardEditorItem)
    /// The settings of a view, `nil` for a new one.
    case view(index: Int?)
    /// Which kind of section to add to a view.
    case createSection(viewIndex: Int)
    /// How the header or the footer of a view is laid out.
    case viewPart(DashboardViewPart, viewIndex: Int)
    /// Which view a card or a section is to be moved to, or which dashboard a view.
    case move(DashboardConfigPath)
    /// The configuration of the whole dashboard.
    case rawConfiguration

    public var id: String {
        switch self {
        case let .item(item): "item/\(item.id)"
        case let .view(index): "view/\(index.map(String.init) ?? "new")"
        case let .createSection(index): "section/\(index)"
        case let .viewPart(part, index): "\(part.rawValue)/\(index)"
        case let .move(path): "move/\(path)"
        case .rawConfiguration: "raw"
        }
    }
}
