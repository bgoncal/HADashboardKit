import Foundation

/// The `plant-status` card: how a plant is doing, reading by reading. `PlantStatusCardConfig` in
/// the frontend.
public struct HADashboardPlantStatusCard: Equatable, Sendable {
    public let name: HADashboardEntityContent?
    public let entity: String
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.name = HADashboardEntityContent(name: value["name"])
        self.entity = entity
        self.theme = value["theme"]?.stringValue
    }
}
