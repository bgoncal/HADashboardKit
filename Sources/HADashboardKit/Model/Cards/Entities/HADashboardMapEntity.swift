import Foundation

/// An entity on a map: its marker, and what the marker says. `MapEntityConfig` in the frontend.
public struct HADashboardMapEntity: Equatable, Sendable {
    public let entity: String
    public let name: String?
    public let icon: String?
    public let image: String?
    public let timeFormat: HADashboardTimestampFormat?
    public let labelMode: HADashboardMapLabelMode?
    public let attribute: String?
    public let unit: String?
    public let isInFocus: Bool?
    public let color: String?

    public init?(value: HADashboardValue) {
        let value: HADashboardValue = value.stringValue.map { ["entity": .string($0)] } ?? value
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = value["name"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.image = value["image"]?.stringValue
        self.timeFormat = HADashboardTimestampFormat(value: value["time_format"])
        self.labelMode = value.word("label_mode", unknown: .unknown)
        self.attribute = value["attribute"]?.stringValue
        self.unit = value["unit"]?.stringValue
        self.isInFocus = value["focus"]?.boolValue
        self.color = value["color"]?.stringValue
    }

    /// Reads a list whose entries are each a mapping or the bare id of an entity.
    static func list(from value: HADashboardValue?) -> [HADashboardMapEntity] {
        (value?.arrayValue ?? []).compactMap(HADashboardMapEntity.init(value:))
    }
}
