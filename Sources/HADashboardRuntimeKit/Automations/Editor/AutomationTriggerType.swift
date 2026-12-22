import Foundation

/// The triggers the frontend has an editor for (`LegacyTrigger` of `src/data/automation.ts`), by
/// what `trigger` (formerly `platform`) names. A trigger an integration offers (`light.turned_on`)
/// is `platform`; a group of triggers is `list`.
public enum AutomationTriggerType: String, CaseIterable, Sendable {
    case state
    case numericState = "numeric_state"
    case time
    case timePattern = "time_pattern"
    case sun
    case zone
    case device
    case event
    case template
    case homeassistant
    case webhook
    case mqtt
    case geoLocation = "geo_location"
    case tag
    case calendar
    case conversation
    case persistentNotification = "persistent_notification"
    /// `{triggers: […]}`: a list of triggers in a trigger's place.
    case list
    /// A trigger an integration offers, named `<domain>.<name>`, with a target and options.
    case platform
    /// A trigger this package does not know.
    case unknown

    /// The types the editor offers to add, in the frontend's order of use.
    public static let offered: [AutomationTriggerType] = [
        .state, .numericState, .time, .timePattern, .sun, .zone, .device, .event, .template, .homeassistant,
        .webhook, .calendar, .conversation, .mqtt, .tag, .geoLocation, .persistentNotification,
    ]

    /// The type of a trigger as written.
    public init(_ trigger: HADashboardValue) {
        if trigger["triggers"] != nil, trigger["trigger"] == nil, trigger["platform"] == nil {
            self = .list
            return
        }
        guard let name = trigger["trigger"]?.stringValue ?? trigger["platform"]?.stringValue else {
            self = .unknown
            return
        }
        if let type = AutomationTriggerType(rawValue: name), type != .list, type != .platform, type != .unknown {
            self = type
        } else {
            self = name.contains(".") ? .platform : .unknown
        }
    }
}
