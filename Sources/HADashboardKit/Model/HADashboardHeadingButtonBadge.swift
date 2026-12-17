import Foundation

/// A button in a heading: the frontend's `ButtonHeadingBadgeConfig`.
public struct HADashboardHeadingButtonBadge: Equatable, Sendable {
    public let text: String?
    /// What the button says to assistive technology, when its text alone is not enough.
    public let label: String?
    public let icon: String?
    public let color: String?
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init(value: HADashboardValue) {
        self.text = value["text"]?.stringValue
        self.label = value["label"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
