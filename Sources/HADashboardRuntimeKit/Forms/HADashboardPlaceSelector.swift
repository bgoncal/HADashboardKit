import Foundation

/// The options of an area or a floor selector, which are the same: the places offered are those
/// with a device or an entity the filters let through, and the selector may take several. The
/// frontend's `AreaSelector` and `FloorSelector`.
public struct HADashboardPlaceSelector: Equatable, Sendable {
    public let isMultiple: Bool
    public let entityFilters: [HADashboardEntitySelectorFilter]
    public let deviceFilters: [HADashboardDeviceSelectorFilter]

    public init(
        isMultiple: Bool = false,
        entityFilters: [HADashboardEntitySelectorFilter] = [],
        deviceFilters: [HADashboardDeviceSelectorFilter] = []
    ) {
        self.isMultiple = isMultiple
        self.entityFilters = entityFilters
        self.deviceFilters = deviceFilters
    }

    init(_ value: HADashboardValue) {
        self.init(
            isMultiple: value.flag("multiple"),
            entityFilters: value.oneOrMany("entity").map(HADashboardEntitySelectorFilter.init),
            deviceFilters: value.oneOrMany("device").map(HADashboardDeviceSelectorFilter.init)
        )
    }
}
