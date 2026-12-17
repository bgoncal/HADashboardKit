import Foundation

/// The `state-label` badge: an entity's state in a circle over its name, as badges were before
/// the `entity` badge. `StateLabelBadgeConfig` in the frontend.
public struct HADashboardStateLabelBadge: Equatable, Sendable {
    public let entity: String
    public let name: String?
    public let icon: String?
    public let image: String?
    public let color: String?
    public let showsName: Bool?
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = value["name"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.image = value["image"]?.stringValue
        self.color = value["color"]?.stringValue
        self.showsName = value["show_name"]?.boolValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
