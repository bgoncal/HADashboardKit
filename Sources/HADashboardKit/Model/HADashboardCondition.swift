import Foundation

/// A condition that shows or hides a card, badge or section: the frontend's `Condition`.
public indirect enum HADashboardCondition: Equatable, Sendable {
    /// The entity's state, or one of its attributes, is (or is not) one of the values.
    case state(entity: String?, attribute: String?, state: [String]?, stateNot: [String]?)
    case numericState(entity: String?, attribute: String?, above: Double?, below: Double?)
    /// A CSS media query on the window, in practice a width range.
    case screen(mediaQuery: String?)
    /// How many columns the view has room for: one on a phone, more on a wide screen.
    case viewColumns(min: Int?, max: Int?)
    case user(ids: [String])
    /// The time of day is in a window, on some days of the week. Times are `HH:MM` or
    /// `HH:MM:SS`; a window whose end is before its start runs over midnight.
    case time(after: String?, before: String?, weekdays: [String])
    /// Where the user is: in one of some zones, or away from home.
    case location(HADashboardLocationCondition)
    case and([HADashboardCondition])
    case or([HADashboardCondition])
    case not([HADashboardCondition])
    /// A condition the server checks rather than the dashboard (`sun`, `zone`, `template`,
    /// `device`…), or one newer than this version of the package: its name and its whole
    /// configuration. This package cannot check it, so it never holds, which hides what it guards
    /// rather than showing it when it should not be.
    case unknown(String, configuration: HADashboardValue)

    /// Reads a condition as a configuration has it.
    public init(value: HADashboardValue) {
        // A condition without `condition` is the conditional card's original state condition.
        switch value["condition"]?.stringValue ?? "state" {
        case "state":
            self = .state(
                entity: value["entity_id"]?.stringValue ?? value["entity"]?.stringValue,
                attribute: value["attribute"]?.stringValue,
                state: value["state"]?.stringArrayValue,
                stateNot: value["state_not"]?.stringArrayValue
            )
        case "numeric_state":
            self = .numericState(
                entity: value["entity_id"]?.stringValue ?? value["entity"]?.stringValue,
                attribute: value["attribute"]?.stringValue,
                above: value["above"]?.doubleValue,
                below: value["below"]?.doubleValue
            )
        case "screen":
            self = .screen(mediaQuery: value["media_query"]?.stringValue)
        case "view_columns":
            self = .viewColumns(min: value["min"]?.intValue, max: value["max"]?.intValue)
        case "user":
            self = .user(ids: value["users"]?.stringArrayValue ?? [])
        case "time":
            self = .time(
                after: value["after"]?.stringValue,
                before: value["before"]?.stringValue,
                weekdays: value["weekdays"]?.stringArrayValue ?? []
            )
        case "location":
            self = .location(HADashboardLocationCondition(value: value))
        case "and":
            self = .and(Self.list(from: value["conditions"]))
        case "or":
            self = .or(Self.list(from: value["conditions"]))
        case "not":
            self = .not(Self.list(from: value["conditions"]))
        case let other:
            self = .unknown(other, configuration: value)
        }
    }

    /// Reads a list of conditions. One condition alone is a list of one, as the frontend's
    /// `and`, `or` and `not` accept it.
    static func list(from value: HADashboardValue?) -> [HADashboardCondition] {
        guard let value else {
            return []
        }
        if value.objectValue != nil {
            return [HADashboardCondition(value: value)]
        }
        return (value.arrayValue ?? []).map(HADashboardCondition.init(value:))
    }
}
