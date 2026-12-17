import Foundation

/// The `button` card: an icon over a name, which acts on a tap. `ButtonCardConfig` in the frontend.
public struct HADashboardButtonCard: Equatable, Sendable {
    public let entity: String?
    public let name: HADashboardEntityContent?
    public let icon: String?
    public let color: String?
    public let showsName: Bool
    public let showsIcon: Bool
    public let showsState: Bool
    /// `nil` when the card does not say: a tap then toggles what can be toggled and shows the
    /// details of anything else.
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let iconHeight: String?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    public let doubleTapAction: HADashboardAction?
    /// The deprecated way to ask for the state's colour, which `color` replaced.
    public let usesStateColor: Bool?

    public init(value: HADashboardValue) {
        self.entity = value["entity"]?.stringValue
        self.name = HADashboardEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.showsName = value["show_name"]?.boolValue ?? true
        self.showsIcon = value["show_icon"]?.boolValue ?? true
        self.showsState = value["show_state"]?.boolValue ?? false
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.iconHeight = value["icon_height"]?.stringValue
        self.theme = value["theme"]?.stringValue
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
        self.usesStateColor = value["state_color"]?.boolValue
    }
}
