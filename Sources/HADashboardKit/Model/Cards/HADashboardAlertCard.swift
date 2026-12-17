import Foundation

/// The `alert` card: an entity that needs attention, in the colour of how badly.
/// `AlertCardConfig` in the frontend.
public struct HADashboardAlertCard: Equatable, Sendable {
    public let entity: String
    /// A colour name of the frontend's: `red` for an alert, `amber` for a warning.
    public let alertColor: String?
    public let name: HADashboardEntityContent?
    public let icon: String?
    public let clearColor: String?
    public let pulses: Bool?
    public let hidesState: Bool?
    public let isVertical: Bool?
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.alertColor = value["alert_color"]?.stringValue
        self.name = HADashboardEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.clearColor = value["clear_color"]?.stringValue
        self.pulses = value["pulse"]?.boolValue
        self.hidesState = value["hide_state"]?.boolValue
        self.isVertical = value["vertical"]?.boolValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
