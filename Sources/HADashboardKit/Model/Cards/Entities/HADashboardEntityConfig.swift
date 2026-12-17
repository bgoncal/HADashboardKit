import Foundation

/// An entity as a card lists it: by its id alone, or with how it is named and drawn. `EntityConfig`
/// in the frontend.
public struct HADashboardEntityConfig: Equatable, Sendable {
    public let entity: String
    /// The kind of row the entry asks for, where it is one.
    public let type: String?
    public let name: HADashboardEntityContent?
    public let icon: String?
    public let image: String?
    public let timeFormat: HADashboardTimestampFormat?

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
    }

    /// Reads a list whose entries are each a mapping or the bare id of an entity.
    static func list(from value: HADashboardValue?) -> [HADashboardEntityConfig] {
        (value?.arrayValue ?? []).compactMap(HADashboardEntityConfig.init(value:))
    }
}
