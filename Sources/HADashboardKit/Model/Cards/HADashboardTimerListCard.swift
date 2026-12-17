import Foundation

/// The `timer-list` card: the timers of a timer list. `TimerListCardConfig` in the frontend.
public struct HADashboardTimerListCard: Equatable, Sendable {
    public let title: String?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    public let entity: String?
    public let hidesCreate: Bool?

    public init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        self.theme = value["theme"]?.stringValue
        self.entity = value["entity"]?.stringValue
        self.hidesCreate = value["hide_create"]?.boolValue
    }
}
