import HADashboardKit

/// Where a card or a badge being edited is, which decides what can be done with it.
public enum DashboardEditPlace: String, CaseIterable, Sendable {
    /// In a section's grid.
    case section
    /// In a view that lays its cards out itself (`masonry`).
    case column
    /// In a view with a main column and a sidebar (`sidebar`).
    case sidebarView
    /// The only card a view shows (`panel`).
    case panel
    /// The card at the top of a view of sections.
    case header
    /// The card at the bottom of a view of sections.
    case footer
    /// A card of the view itself in a view of sections: it came from a view of another layout and
    /// waits to be moved to a section ("Imported cards").
    case imported

    /// Where the cards in a view's own list are.
    public init(viewType: HADashboardViewType) {
        switch viewType {
        case .sections: self = .imported
        case .panel: self = .panel
        case .sidebar: self = .sidebarView
        case .masonry, .unknown: self = .column
        }
    }
}
