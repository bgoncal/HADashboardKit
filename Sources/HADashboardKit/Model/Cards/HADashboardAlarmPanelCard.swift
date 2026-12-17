import Foundation

/// The `alarm-panel` card: an alarm's state over the buttons that arm it and the keypad that
/// disarms it. `AlarmPanelCardConfig` in the frontend.
public struct HADashboardAlarmPanelCard: Equatable, Sendable {
    public let entity: String
    public let name: HADashboardEntityContent?
    public let states: [HADashboardAlarmPanelState]?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self.name = HADashboardEntityContent(name: value["name"])
        self.states = value.words("states", unknown: .unknown)
        self.theme = value["theme"]?.stringValue
    }
}
