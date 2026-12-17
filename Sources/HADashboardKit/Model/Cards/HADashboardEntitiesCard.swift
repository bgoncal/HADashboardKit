import Foundation

/// A list of entities, one per row: the frontend's `EntitiesCardConfig`.
public struct HADashboardEntitiesCard: Equatable, Sendable {
    public let title: String?
    /// Every row, in order: entities, and the dividers, sections, buttons and other rows between
    /// them.
    public let rows: [HADashboardRow]
    public let showsHeaderToggle: Bool?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    public let icon: String?
    public let header: HADashboardHeaderFooter?
    public let footer: HADashboardHeaderFooter?
    /// The deprecated way to ask for the state's colour, which `color` replaced.
    public let usesStateColor: Bool?
    public let color: String?

    public init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        self.rows = HADashboardRow.list(from: value["entities"])
        self.showsHeaderToggle = value["show_header_toggle"]?.boolValue
        self.theme = value["theme"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.header = HADashboardHeaderFooter(value: value["header"])
        self.footer = HADashboardHeaderFooter(value: value["footer"])
        self.usesStateColor = value["state_color"]?.boolValue
        self.color = value["color"]?.stringValue
    }

    /// The rows that are an entity's, in order, for a reader that only wants those.
    public var entityRows: [HADashboardEntityRow] {
        rows.compactMap { row in
            if case let .entity(entity) = row.content {
                return entity
            }
            return nil
        }
    }
}
