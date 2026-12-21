import Foundation

/// The options of a target selector: which entities and devices may be targeted. The frontend's
/// `TargetSelector`.
public struct HADashboardTargetSelector: Equatable, Sendable {
    public let entityFilters: [HADashboardEntitySelectorFilter]
    public let deviceFilters: [HADashboardDeviceSelectorFilter]
    public let primaryEntitiesOnly: Bool

    public init(
        entityFilters: [HADashboardEntitySelectorFilter] = [],
        deviceFilters: [HADashboardDeviceSelectorFilter] = [],
        primaryEntitiesOnly: Bool = false
    ) {
        self.entityFilters = entityFilters
        self.deviceFilters = deviceFilters
        self.primaryEntitiesOnly = primaryEntitiesOnly
    }

    init(_ value: HADashboardValue) {
        self.init(
            entityFilters: value.oneOrMany("entity").map(HADashboardEntitySelectorFilter.init),
            deviceFilters: value.oneOrMany("device").map(HADashboardDeviceSelectorFilter.init),
            primaryEntitiesOnly: value.flag("primary_entities_only")
        )
    }
}
