import Foundation

/// An entity's state in a heading: the frontend's `EntityHeadingBadgeConfig`.
public struct HADashboardHeadingEntityBadge: Equatable, Sendable {
    public let entity: String
    /// What the badge reads. `nil` is the entity's state.
    public let content: HADashboardEntityContent?
    public let icon: String?
    public let showsIcon: Bool
    public let color: String?
    public let tapAction: HADashboardAction?
    public let name: String?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        if let content = HADashboardEntityContent(value: value["content"]) {
            self.content = content
        } else if value["show_state"]?.boolValue == false {
            self.content = .hidden
        } else {
            self.content = HADashboardEntityContent(stateContent: value["state_content"])
        }
        self.icon = value["icon"]?.stringValue
        self.showsIcon = value["show_icon"]?.boolValue ?? true
        self.color = value["color"]?.stringValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.name = value["name"]?.stringValue
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
