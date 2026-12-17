import Foundation

/// The `thermostat` card: a climate entity's dial. `ThermostatCardConfig` in the frontend.
public struct HADashboardThermostatCard: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    /// Whether the large number is the measured temperature rather than the target.
    public let showsCurrentAsPrimary: Bool
    public let features: [HADashboardCardFeature]
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
        self.showsCurrentAsPrimary = value["show_current_as_primary"]?.boolValue ?? false
        self.features = HADashboardCardFeature.list(from: value["features"])
        self.theme = value["theme"]?.stringValue
    }
}
