import Foundation

/// The `entity-filter` card: another card, given only those of its entities that meet some
/// conditions. `EntityFilterCardConfig` in the frontend.
public struct HADashboardEntityFilterCard: Equatable, Sendable {
    public let entities: [HADashboardFilterEntity]
    /// A CSS filter for each state the entity can be in, by state.
    public let stateFilter: [HADashboardStateFilter]?
    public let conditions: [HADashboardCondition]
    /// The card the entities that pass are shown in, without its entities. `nil` is an `entities`
    /// card.
    public let card: HADashboardValue?
    public let showsEmpty: Bool?

    public init(value: HADashboardValue) {
        self.entities = HADashboardFilterEntity.list(from: value["entities"])
        self.stateFilter = HADashboardStateFilter.list(from: value["state_filter"])
        self.conditions = HADashboardCondition.list(from: value["conditions"])
        self.card = value["card"]
        self.showsEmpty = value["show_empty"]?.boolValue
    }
}
