import Foundation

/// One share of a `distribution` card. `DistributionEntityConfig` in the frontend.
public struct HADashboardDistributionEntity: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    public let icon: String?
    public let image: String?
    public let timeFormat: HADashboardTimestampFormat?
    public let color: String?

    public init?(value: HADashboardValue) {
        let value: HADashboardValue = value.stringValue.map { ["entity": .string($0)] } ?? value
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.image = value["image"]?.stringValue
        self.timeFormat = HADashboardTimestampFormat(value: value["time_format"])
        self.color = value["color"]?.stringValue
    }

    /// Reads a list whose entries are each a mapping or the bare id of an entity.
    static func list(from value: HADashboardValue?) -> [HADashboardDistributionEntity] {
        (value?.arrayValue ?? []).compactMap(HADashboardDistributionEntity.init(value:))
    }
}
