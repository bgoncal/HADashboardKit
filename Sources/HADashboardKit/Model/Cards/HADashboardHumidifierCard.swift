import Foundation

/// The `humidifier` card: a dial for the humidity a humidifier aims at. `HumidifierCardConfig` in
/// the frontend.
public struct HADashboardHumidifierCard: Equatable, Sendable {
    public let entity: String
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    public let name: HADashboardEntityContent?
    public let showsCurrentAsPrimary: Bool?
    public let features: [HADashboardCardFeature]

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.theme = value["theme"]?.stringValue
        self.name = HADashboardEntityContent(name: value["name"])
        self.showsCurrentAsPrimary = value["show_current_as_primary"]?.boolValue
        self.features = HADashboardCardFeature.list(from: value["features"])
    }
}
