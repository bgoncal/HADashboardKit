import Foundation

/// The `light` card: a light's icon, which toggles it, over its name. `LightCardConfig` in the
/// frontend.
public struct HADashboardLightCard: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    public let icon: String?
    public let tapAction: HADashboardAction?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.theme = value["theme"]?.stringValue
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
    }
}
