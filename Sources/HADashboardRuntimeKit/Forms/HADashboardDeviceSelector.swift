import Foundation

/// The options of a device selector: which devices it offers, by what they are and by the
/// entities they have, and whether it takes several. The frontend's `DeviceSelector`, the
/// deprecated `integration`, `manufacturer` and `model` written beside `filter` read into it.
public struct HADashboardDeviceSelector: Equatable, Sendable {
    public let isMultiple: Bool
    public let filters: [HADashboardDeviceSelectorFilter]
    /// A device is offered when it has an entity one of them lets through.
    public let entityFilters: [HADashboardEntitySelectorFilter]

    public init(
        isMultiple: Bool = false,
        filters: [HADashboardDeviceSelectorFilter] = [],
        entityFilters: [HADashboardEntitySelectorFilter] = []
    ) {
        self.isMultiple = isMultiple
        self.filters = filters
        self.entityFilters = entityFilters
    }

    init(_ value: HADashboardValue) {
        var filters = value.oneOrMany("filter").map(HADashboardDeviceSelectorFilter.init)
        if filters.isEmpty, value["integration"] != nil || value["manufacturer"] != nil || value["model"] != nil {
            filters = [HADashboardDeviceSelectorFilter(value)]
        }
        self.init(
            isMultiple: value.flag("multiple"),
            filters: filters,
            entityFilters: value.oneOrMany("entity").map(HADashboardEntitySelectorFilter.init)
        )
    }
}
