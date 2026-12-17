import Foundation

/// The `shortcut` badge: an icon and a few words that act on a tap, with no entity behind them.
/// `ShortcutBadgeConfig` in the frontend.
public struct HADashboardShortcutBadge: Equatable, Sendable {
    public let text: String?
    public let icon: String?
    public let color: String?
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init(value: HADashboardValue) {
        self.text = value["text"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
