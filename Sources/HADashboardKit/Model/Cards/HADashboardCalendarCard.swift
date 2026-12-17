import Foundation

/// The `calendar` card: the events of one or more calendars, by month, week, day or as a list.
/// `CalendarCardConfig` in the frontend.
public struct HADashboardCalendarCard: Equatable, Sendable {
    public let entities: [String]
    public let initialView: HADashboardCalendarView?
    public let title: String?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    public let showsAddEvent: Bool?
    public let addEventStyle: HADashboardCalendarCardAddEventStyle?
    public let addEventSize: HADashboardCalendarCardAddEventSize?

    public init(value: HADashboardValue) {
        self.entities = value["entities"]?.stringArrayValue ?? []
        self.initialView = value.word("initial_view", unknown: .unknown)
        self.title = value["title"]?.stringValue
        self.theme = value["theme"]?.stringValue
        self.showsAddEvent = value["show_add_event"]?.boolValue
        self.addEventStyle = value.word("add_event_style", unknown: .unknown)
        self.addEventSize = value.word("add_event_size", unknown: .unknown)
    }
}
