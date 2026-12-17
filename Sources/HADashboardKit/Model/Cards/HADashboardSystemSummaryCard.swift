import Foundation

/// The configuration the `repairs`, `updates` and `discovered-devices` cards share: a tile that
/// counts something only an administrator acts on.
public struct HADashboardSystemSummaryCard: Equatable, Sendable {
    /// Leaves the card out while there is nothing to count.
    public let hidesWhenEmpty: Bool
    public let isVertical: Bool
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init(value: HADashboardValue) {
        self.hidesWhenEmpty = value["hide_empty"]?.boolValue ?? false
        self.isVertical = value["vertical"]?.boolValue ?? false
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
