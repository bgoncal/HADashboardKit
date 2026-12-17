import Foundation

/// A row showing one attribute of an entity: the frontend's `AttributeRowConfig`.
public struct HADashboardAttributeRow: Equatable, Sendable {
    public let entity: String
    public let attribute: String
    public let name: HADashboardEntityContent?
    public let icon: String?
    /// Text written before and after the value.
    public let prefix: String?
    public let suffix: String?
    public let image: String?
    public let timeFormat: HADashboardTimestampFormat?

    init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue, let attribute = value["attribute"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.attribute = attribute
        self.name = HADashboardEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.prefix = value["prefix"]?.stringValue
        self.suffix = value["suffix"]?.stringValue
        self.image = value["image"]?.stringValue
        self.timeFormat = HADashboardTimestampFormat(value: value["time_format"])
    }
}
