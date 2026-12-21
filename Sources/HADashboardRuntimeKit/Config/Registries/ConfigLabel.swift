import Foundation

/// A label (`LabelRegistryEntry` of `config/label_registry/list`).
public struct ConfigLabel: Identifiable, Equatable, Sendable {
    public var id: String {
        labelId
    }

    public let labelId: String
    public let name: String
    public let icon: String?
    /// A colour of the frontend's palette by name (`red`, `indigo`), or a CSS colour.
    public let color: String?
    public let description: String?

    public init(labelId: String, name: String, icon: String? = nil, color: String? = nil, description: String? = nil) {
        self.labelId = labelId
        self.name = name
        self.icon = icon
        self.color = color
        self.description = description
    }

    public init?(value: HADashboardValue) {
        guard let labelId = value["label_id"]?.stringValue else {
            return nil
        }
        self.init(
            labelId: labelId,
            name: value["name"]?.stringValue ?? labelId,
            icon: value["icon"]?.stringValue,
            color: value["color"]?.stringValue,
            description: value["description"]?.stringValue
        )
    }

    /// Reads the reply to `config/label_registry/list`, sorted by name as the labels page sorts them.
    public static func list(from value: HADashboardValue) -> [ConfigLabel] {
        (value.arrayValue ?? []).compactMap(ConfigLabel.init(value:))
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
