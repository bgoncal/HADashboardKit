import Foundation

/// The `date` card: today's date, written large. `DateCardConfig` in the frontend.
public struct HADashboardDateCard: Equatable, Sendable {
    public let title: String?
    public let dateSize: HADashboardDateCardDateSize?
    public let dateFormat: HADashboardDateFormat?
    public let timeZone: String?
    public let hasNoBackground: Bool?

    public init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        self.dateSize = value.word("date_size", unknown: .unknown)
        self.dateFormat = HADashboardDateFormat(value: value["date_format"])
        self.timeZone = value["time_zone"]?.stringValue
        self.hasNoBackground = value["no_background"]?.boolValue
    }
}
