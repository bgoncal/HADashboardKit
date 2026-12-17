import Foundation

/// A row with a button that performs an action: the frontend's `CallServiceConfig`.
public struct HADashboardActionRow: Equatable, Sendable {
    public let name: String?
    public let icon: String?
    /// The button's own label. `nil` leaves it to whoever draws the row.
    public let actionName: String?
    public let call: HADashboardServiceCall
    public let entity: String?
    public let image: String?
    public let timeFormat: HADashboardTimestampFormat?

    init?(value: HADashboardValue) {
        // `service` and `service_data` are the names from before actions were called actions.
        let action = value["action"]?.stringValue ?? value["service"]?.stringValue
        guard let parts = action?.split(separator: ".", maxSplits: 1), parts.count == 2 else {
            return nil
        }
        self.call = HADashboardServiceCall(
            domain: String(parts[0]),
            service: String(parts[1]),
            target: value["target"],
            data: value["data"] ?? value["service_data"]
        )
        self.name = value["name"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.actionName = value["action_name"]?.stringValue
        self.entity = value["entity"]?.stringValue
        self.image = value["image"]?.stringValue
        self.timeFormat = HADashboardTimestampFormat(value: value["time_format"])
    }
}
