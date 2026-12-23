import Foundation

/// The options of a state selector: whose states it offers, or the values of one of its
/// attributes. The frontend's `StateSelector`.
public struct HADashboardStateSelector: Equatable, Sendable {
    public let entityIds: [String]
    public let attribute: String?
    public let isMultiple: Bool
    /// `reorder`: whether the states picked are kept in an order of the user's.
    public let reorder: Bool
    /// `hide_states`: the states not offered.
    public let hiddenStates: [String]
    /// `extra_options`: what is offered beside the states.
    public let extraOptions: [HADashboardSelectOption]

    public init(
        entityIds: [String] = [],
        attribute: String? = nil,
        isMultiple: Bool = false,
        reorder: Bool = false,
        hiddenStates: [String] = [],
        extraOptions: [HADashboardSelectOption] = []
    ) {
        self.entityIds = entityIds
        self.attribute = attribute
        self.isMultiple = isMultiple
        self.reorder = reorder
        self.hiddenStates = hiddenStates
        self.extraOptions = extraOptions
    }

    init(_ value: HADashboardValue) {
        self.init(
            entityIds: value.oneOrMany("entity_id").compactMap(\.stringValue),
            attribute: value["attribute"]?.stringValue,
            isMultiple: value.flag("multiple"),
            reorder: value.flag("reorder"),
            hiddenStates: value["hide_states"]?.stringArrayValue ?? [],
            extraOptions: HADashboardSelectOption.options(value["extra_options"])
        )
    }
}
