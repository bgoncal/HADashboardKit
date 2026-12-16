import Foundation

/// A list of entities, one per row: the frontend's `EntitiesCardConfig`.
public struct HADashboardEntitiesCard: Equatable, Sendable {
    public let title: String?
    /// Every row, in order: entities, and the dividers, sections, buttons and other rows between
    /// them.
    public let rows: [HADashboardRow]

    public init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        self.rows = HADashboardRow.list(from: value["entities"])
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
