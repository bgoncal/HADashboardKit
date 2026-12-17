import Foundation

/// The `entity-filter` badge: a badge for each of some entities that meets some conditions.
/// `EntityFilterBadgeConfig` in the frontend.
public struct HADashboardEntityFilterBadge: Equatable, Sendable {
    public let entities: [HADashboardFilterEntity]
    /// The states that pass, as they were written before conditions.
    public let stateFilter: [HADashboardStateFilter]?
    public let conditions: [HADashboardCondition]

    public init(value: HADashboardValue) {
        self.entities = HADashboardFilterEntity.list(from: value["entities"])
        self.stateFilter = HADashboardStateFilter.list(from: value["state_filter"])
        self.conditions = HADashboardCondition.list(from: value["conditions"])
    }
}
