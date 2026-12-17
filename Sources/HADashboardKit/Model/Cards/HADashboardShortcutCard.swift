import Foundation

/// A shortcut to another page: the frontend's `ShortcutCardConfig`.
public struct HADashboardShortcutCard: Equatable, Sendable {
    public let label: String?
    public let description: String?
    public let icon: String?
    public let color: String?
    public let isVertical: Bool
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init(value: HADashboardValue) {
        self.label = value["label"]?.stringValue
        self.description = value["description"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.isVertical = value["vertical"]?.boolValue ?? false
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
