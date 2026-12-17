import Foundation

/// A line of an entity's recent past over or under the rows of an entities card:
/// `GraphHeaderFooterConfig` in the frontend.
public struct HADashboardGraphHeaderFooter: Equatable, Sendable {
    public let entity: String
    /// How many points an hour the line is drawn from: 1 or 2.
    public let detail: Int?
    public let hoursToShow: Double?
    public let limits: HADashboardRange?

    init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.detail = value["detail"]?.intValue
        self.hoursToShow = value["hours_to_show"]?.doubleValue
        self.limits = HADashboardRange(value: value["limits"])
    }
}
