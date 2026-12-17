import Foundation

/// An entity over the picture of a `picture-glance` card: an icon, or its state with `show_state`.
/// `PictureGlanceEntityConfig` in the frontend.
public struct HADashboardPictureGlanceEntity: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    public let icon: String?
    public let image: String?
    public let timeFormat: HADashboardTimestampFormat?
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?
    public let showsState: Bool?
    public let attribute: String?
    public let prefix: String?
    public let suffix: String?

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
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
        self.showsState = value["show_state"]?.boolValue
        self.attribute = value["attribute"]?.stringValue
        self.prefix = value["prefix"]?.stringValue
        self.suffix = value["suffix"]?.stringValue
    }

    /// Reads a list whose entries are each a mapping or the bare id of an entity.
    static func list(from value: HADashboardValue?) -> [HADashboardPictureGlanceEntity] {
        (value?.arrayValue ?? []).compactMap(HADashboardPictureGlanceEntity.init(value:))
    }
}
