import Foundation

/// The `alert` badge: an entity in one colour while it needs attention and another while it does
/// not. `AlertBadgeConfig` in the frontend.
public struct HADashboardAlertBadge: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    public let icon: String?
    /// A colour name of the frontend's for the entity while it is in one of its alert states.
    public let alertColor: String?
    /// The colour for the rest of the time.
    public let clearColor: String?
    public let showsName: Bool
    public let showsState: Bool
    public let showsIcon: Bool
    public let tapAction: HADashboardAction?
    public let pulses: Bool?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.alertColor = value["alert_color"]?.stringValue
        self.clearColor = value["clear_color"]?.stringValue
        self.showsName = value["show_name"]?.boolValue ?? true
        self.showsState = value["show_state"]?.boolValue ?? false
        self.showsIcon = value["show_icon"]?.boolValue ?? true
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.pulses = value["pulse"]?.boolValue
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
