import Foundation

/// A row with one button: the frontend's `ButtonRowConfig`.
public struct HADashboardButtonRow: Equatable, Sendable {
    /// The entity the row is about, when it has one: its actions fall back to it.
    public let entity: String?
    public let name: String?
    public let icon: String?
    /// The button's own label. `nil` leaves it to whoever draws the row.
    public let actionName: String?
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?
    public let image: String?
    public let timeFormat: HADashboardTimestampFormat?

    init(value: HADashboardValue) {
        self.entity = value["entity"]?.stringValue
        self.name = value["name"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.actionName = value["action_name"]?.stringValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
        self.image = value["image"]?.stringValue
        self.timeFormat = HADashboardTimestampFormat(value: value["time_format"])
    }
}
