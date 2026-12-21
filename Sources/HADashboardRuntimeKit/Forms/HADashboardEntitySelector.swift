import Foundation

/// The options of an entity selector: which entities it offers, and whether it takes several.
/// The frontend's `EntitySelector`, the deprecated `integration`, `domain` and `device_class`
/// written beside `filter` read into it.
public struct HADashboardEntitySelector: Equatable, Sendable {
    public let isMultiple: Bool
    public let includeEntities: [String]
    public let excludeEntities: [String]
    /// The entity is offered when any of them lets it through; all are when there is none.
    public let filters: [HADashboardEntitySelectorFilter]
    public let reorder: Bool

    public init(
        isMultiple: Bool = false,
        includeEntities: [String] = [],
        excludeEntities: [String] = [],
        filters: [HADashboardEntitySelectorFilter] = [],
        reorder: Bool = false
    ) {
        self.isMultiple = isMultiple
        self.includeEntities = includeEntities
        self.excludeEntities = excludeEntities
        self.filters = filters
        self.reorder = reorder
    }

    init(_ value: HADashboardValue) {
        var filters = value.oneOrMany("filter").map(HADashboardEntitySelectorFilter.init)
        if filters.isEmpty, value["integration"] != nil || value["domain"] != nil || value["device_class"] != nil {
            filters = [HADashboardEntitySelectorFilter(value)]
        }
        self.init(
            isMultiple: value.flag("multiple"),
            includeEntities: value["include_entities"]?.stringArrayValue ?? [],
            excludeEntities: value["exclude_entities"]?.stringArrayValue ?? [],
            filters: filters,
            reorder: value.flag("reorder")
        )
    }

    /// Whether an entity is offered.
    public func offers(
        entityId: String,
        deviceClass: String?,
        integration: String?,
        supportedFeatures: Int,
        unit: String?
    ) -> Bool {
        if !includeEntities.isEmpty, !includeEntities.contains(entityId) {
            return false
        }
        if excludeEntities.contains(entityId) {
            return false
        }
        return filters.isEmpty || filters.contains {
            $0.matches(
                entityId: entityId,
                deviceClass: deviceClass,
                integration: integration,
                supportedFeatures: supportedFeatures,
                unit: unit
            )
        }
    }
}
