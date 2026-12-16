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
    }
}
