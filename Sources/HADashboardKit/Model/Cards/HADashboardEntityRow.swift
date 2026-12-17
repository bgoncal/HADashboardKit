import Foundation

/// An entity as a row of an entities card or an entry of a glance card: the frontend's
/// `EntityConfig`.
public struct HADashboardEntityRow: Equatable, Sendable, Identifiable {
    public let id: String
    public let entity: String
    public let name: HADashboardEntityContent?
    public let icon: String?
    public let tapAction: HADashboardAction?
    public let type: String?
    public let image: String?
    public let timeFormat: HADashboardTimestampFormat?
    /// What goes under the name: `last-changed`, `entity-id`, an attribute, or several of them.
    public let secondaryInfo: [String]?
    public let actionName: String?
    public let action: String?
    /// Deprecated in the frontend, and still read by it.
    public let service: String?
    public let serviceData: HADashboardValue?
    public let data: HADashboardValue?
    public let url: String?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?
    /// The deprecated way to ask for the state's colour, which `color` replaced.
    public let usesStateColor: Bool?
    public let color: String?
    public let showsName: Bool?
    public let showsIcon: Bool?
    public let showsLastChanged: Bool?
    public let showsState: Bool?
    /// What a row with a button (a script, a scene, a lock) asks before it acts.
    public let confirmation: HADashboardActionConfirmation?

    init?(value: HADashboardValue, index: Int) {
        // A bare entity id is a row with every default.
        if let entity = value.stringValue {
            self.entity = entity
            self.name = nil
            self.icon = nil
            self.tapAction = nil
        } else {
            guard let entity = value["entity"]?.stringValue else {
                return nil
            }
            self.entity = entity
            self.name = HADashboardEntityContent(name: value["name"])
            self.icon = value["icon"]?.stringValue
            self.tapAction = HADashboardAction(value: value["tap_action"])
        }
        self.id = "\(index):\(entity)"
        self.type = value["type"]?.stringValue
        self.image = value["image"]?.stringValue
        self.timeFormat = HADashboardTimestampFormat(value: value["time_format"])
        self.secondaryInfo = value["secondary_info"]?.stringArrayValue
        self.actionName = value["action_name"]?.stringValue
        self.action = value["action"]?.stringValue
        self.service = value["service"]?.stringValue
        self.serviceData = value["service_data"]
        self.data = value["data"]
        self.url = value["url"]?.stringValue
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
        self.usesStateColor = value["state_color"]?.boolValue
        self.color = value["color"]?.stringValue
        self.showsName = value["show_name"]?.boolValue
        self.showsIcon = value["show_icon"]?.boolValue
        self.showsLastChanged = value["show_last_changed"]?.boolValue
        self.showsState = value["show_state"]?.boolValue
        self.confirmation = HADashboardActionConfirmation(value: value["confirmation"])
    }
}
