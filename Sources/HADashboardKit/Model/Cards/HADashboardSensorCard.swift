import Foundation

/// The `sensor` card: a sensor's value, over a graph of its recent past when asked for one.
/// `SensorCardConfig` in the frontend.
public struct HADashboardSensorCard: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    public let icon: String?
    public let color: String?
    public let unit: String?
    /// Whether the card asks for its line graph.
    public let showsGraph: Bool
    /// How far back the graph goes.
    public let hoursToShow: Int
    public let detail: Int?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    public let limits: HADashboardRange?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.unit = value["unit"]?.stringValue
        self.showsGraph = value["graph"]?.stringValue == "line"
        self.hoursToShow = value["hours_to_show"]?.intValue ?? 24
        self.detail = value["detail"]?.intValue
        self.theme = value["theme"]?.stringValue
        self.limits = HADashboardRange(value: value["limits"])
    }
}
