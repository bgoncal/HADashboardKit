import Foundation

/// An entity an `entity-filter` watches, with conditions of its own when it has any.
/// `EntityFilterEntityConfig` in the frontend.
public struct HADashboardFilterEntity: Equatable, Sendable {
    public let entity: String
    public let type: String?
    public let name: HADashboardEntityContent?
    public let icon: String?
    public let image: String?
    public let timeFormat: HADashboardTimestampFormat?
    /// A CSS filter for each state the entity can be in, by state.
    public let stateFilter: [HADashboardStateFilter]?
    public let conditions: [HADashboardCondition]

    public init?(value: HADashboardValue) {
        let value: HADashboardValue = value.stringValue.map { ["entity": .string($0)] } ?? value
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.type = value["type"]?.stringValue
        self.name = HADashboardEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.image = value["image"]?.stringValue
        self.timeFormat = HADashboardTimestampFormat(value: value["time_format"])
        self.stateFilter = HADashboardStateFilter.list(from: value["state_filter"])
        self.conditions = HADashboardCondition.list(from: value["conditions"])
    }

    /// Reads a list whose entries are each a mapping or the bare id of an entity.
    static func list(from value: HADashboardValue?) -> [HADashboardFilterEntity] {
        (value?.arrayValue ?? []).compactMap(HADashboardFilterEntity.init(value:))
    }
}
