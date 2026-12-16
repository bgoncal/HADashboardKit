import Foundation

/// A list of entities, one per row: the frontend's `EntitiesCardConfig`.
public struct HADashboardEntitiesCard: Equatable, Sendable {
    public let title: String?
    public let rows: [HADashboardEntityRow]
    /// The types of the rows that are not an entity's (a divider, a button, a section) and have no
    /// model, in order.
    public let unknownRowTypes: [String]

    public init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        let entities = value["entities"]?.arrayValue ?? []
        self.rows = entities.enumerated().compactMap { index, row in
            HADashboardEntityRow(value: row, index: index)
        }
        self.unknownRowTypes = entities.compactMap { $0["type"]?.stringValue }
    }
}
