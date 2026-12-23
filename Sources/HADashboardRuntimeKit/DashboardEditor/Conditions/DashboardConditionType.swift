import HADashboardKit

/// The conditions a dashboard's visibility is made of, in the order the frontend offers them
/// (`UI_CONDITION` of `ha-card-conditions-editor`).
public enum DashboardConditionType: String, CaseIterable, Sendable {
    case location
    case numericState = "numeric_state"
    case state
    case screen
    case time
    case user
    case template
    case sun
    case zone
    case device
    case and
    case not
    case or
    /// Shown when a configuration has one, never offered.
    case viewColumns = "view_columns"
    case unknown

    /// The type of a condition. One that names none is the conditional card's first, of a state.
    public init(_ condition: HADashboardValue) {
        let word = condition["condition"]?.stringValue ?? Self.state.rawValue
        self = Self(rawValue: word) ?? .unknown
    }

    /// - Parameter isFilter: Whether the conditions pick entities, one after the other, which only the
    ///   ones the dashboard checks itself can.
    public static func offered(isFilter: Bool) -> [DashboardConditionType] {
        allCases.filter { type in
            type != .unknown && type != .viewColumns && !(isFilter && type.isCheckedByServer)
        }
    }

    /// Whether the server says if it holds.
    public var isCheckedByServer: Bool {
        [.template, .sun, .zone, .device].contains(self)
    }

    /// Whether it holds other conditions.
    public var isContainer: Bool {
        [.and, .not, .or].contains(self)
    }

    /// The icon of `ICON_CONDITION`.
    public var icon: String {
        switch self {
        case .location: "mdi:map-marker"
        case .numericState: "mdi:numeric"
        case .state: "mdi:state-machine"
        case .screen: "mdi:responsive"
        case .time: "mdi:calendar-clock"
        case .user: "mdi:account"
        case .template: "mdi:code-braces"
        case .sun: "mdi:weather-sunny"
        case .zone: "mdi:map-marker-radius"
        case .device: "mdi:devices"
        case .and: "mdi:ampersand"
        case .not: "mdi:not-equal-variant"
        case .or: "mdi:gate-or"
        case .viewColumns: "mdi:view-column-outline"
        case .unknown: "mdi:help-circle"
        }
    }

    public func label(_ words: DashboardFrontendWords) -> String {
        words.text("condition-editor.condition.\(rawValue).label")
    }

    /// What a new one starts as.
    ///
    /// - Parameter entityId: The entity of the card the condition shows, which its state is asked of.
    public func stub(entityId: String? = nil, isFilter: Bool = false) -> HADashboardValue {
        var stub: [String: HADashboardValue] = ["condition": .string(rawValue)]
        switch self {
        case .state:
            if isFilter {
                stub["state"] = ""
            } else {
                stub["entity_id"] = .string(entityId ?? "")
                stub["state"] = []
            }
        case .numericState:
            if !isFilter {
                stub["entity_id"] = .string(entityId ?? "")
            }
        case .screen: stub["media_query"] = ""
        case .time:
            stub["after"] = "08:00"
            stub["before"] = "17:00"
        case .user: stub["users"] = []
        case .template: stub["value_template"] = ""
        case .zone:
            stub["entity_id"] = ""
            stub["zone"] = ""
        case .device:
            stub["device_id"] = ""
            stub["domain"] = ""
            stub["entity_id"] = ""
        case .and, .not, .or: stub["conditions"] = []
        case .location: stub["target"] = [:]
        case .sun, .viewColumns, .unknown: break
        }
        return .object(stub)
    }
}
