import Foundation

/// A trigger, a condition or an action as the editor's rows hold it: the value as written, and
/// what the row reads of it whatever its type. What the editor has no form for is edited as YAML
/// and written back as it is.
public struct AutomationElement: Equatable, Sendable {
    public let kind: AutomationElementKind
    public var value: HADashboardValue

    public init(kind: AutomationElementKind, value: HADashboardValue) {
        self.kind = kind
        // A condition's shorthands are written out, as the frontend's rows do, so one form edits
        // them all.
        self.value = kind == .condition ? AutomationConditionType.expanded(value) : value
    }

    public var triggerType: AutomationTriggerType {
        AutomationTriggerType(value)
    }

    public var conditionType: AutomationConditionType {
        AutomationConditionType(value)
    }

    public var actionType: AutomationActionType {
        AutomationActionType(value)
    }

    /// What names the element's type in the strings: `state`, `numeric_state`, `service`…; for an
    /// integration's own trigger or condition, its name (`light.turned_on`).
    public var typeKey: String {
        switch kind {
        case .trigger:
            triggerType == .platform || triggerType == .unknown
                ? value["trigger"]?.stringValue ?? AutomationTriggerType.unknown.rawValue
                : triggerType.rawValue
        case .condition:
            conditionType == .platform || conditionType == .unknown
                ? value["condition"]?.stringValue ?? AutomationConditionType.unknown.rawValue
                : conditionType.rawValue
        case .action:
            actionType.stringKey
        case .unknown:
            "unknown"
        }
    }

    /// Whether the editor has a form for the element; otherwise it is edited as YAML.
    public var hasForm: Bool {
        switch kind {
        case .trigger: triggerType != .unknown && triggerType != .platform
        case .condition: conditionType != .unknown && conditionType != .platform
        case .action: actionType != .unknown && value.objectValue != nil
        case .unknown: false
        }
    }

    /// The name the user gave the row.
    public var alias: String? {
        get { value["alias"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 } }
        set { set("alias", newValue.flatMap { $0.isEmpty ? nil : .string($0) }) }
    }

    /// Off for an element the automation skips (`enabled: false`).
    public var isEnabled: Bool {
        get { value["enabled"]?.boolValue ?? true }
        set { set("enabled", newValue ? nil : false) }
    }

    /// An action whose failure does not stop the ones after it.
    public var continuesOnError: Bool {
        get { value["continue_on_error"]?.boolValue ?? false }
        set { set("continue_on_error", newValue ? true : nil) }
    }

    /// A trigger's id, which a "triggered by" condition names.
    public var triggerId: String? {
        get { value["id"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 } }
        set { set("id", newValue.flatMap { $0.isEmpty ? nil : .string($0) }) }
    }

    /// Sets, or with `nil` removes, a key of the element.
    public mutating func set(_ key: String, _ newValue: HADashboardValue?) {
        var object = value.objectValue ?? [:]
        object[key] = newValue
        value = .object(object)
    }

    /// The elements under a key, a single one as a list of one.
    public func list(_ key: String) -> [HADashboardValue] {
        guard let nested = value.objectValue?[key], !nested.isNull else {
            return []
        }
        return nested.arrayValue ?? [nested]
    }

    /// What a new element of a type starts as: the `defaultConfig` of the frontend's editor for it.
    public static func new(trigger type: AutomationTriggerType) -> HADashboardValue {
        switch type {
        case .state, .numericState: ["trigger": .string(type.rawValue), "entity_id": []]
        case .time: ["trigger": "time", "at": ""]
        case .sun: ["trigger": "sun", "event": "sunrise", "offset": 0]
        case .zone: ["trigger": "zone", "entity_id": "", "zone": "", "event": "enter"]
        case .device: ["trigger": "device", "device_id": "", "domain": "", "entity_id": ""]
        case .event: ["trigger": "event", "event_type": ""]
        case .template: ["trigger": "template", "value_template": ""]
        case .homeassistant: ["trigger": "homeassistant", "event": "start"]
        case .webhook:
            ["trigger": "webhook", "allowed_methods": ["POST", "PUT"], "local_only": true, "webhook_id": ""]
        case .mqtt: ["trigger": "mqtt", "topic": ""]
        case .geoLocation: ["trigger": "geo_location", "source": "", "zone": "", "event": "enter"]
        case .tag: ["trigger": "tag", "tag_id": ""]
        case .calendar: ["trigger": "calendar", "entity_id": "", "event": "start", "offset": 0]
        case .conversation: ["trigger": "conversation", "command": ""]
        case .persistentNotification:
            ["trigger": "persistent_notification", "update_type": ["added", "removed"], "notification_id": ""]
        case .list: ["triggers": []]
        case .timePattern, .platform, .unknown: ["trigger": .string(type.rawValue)]
        }
    }

    public static func new(condition type: AutomationConditionType) -> HADashboardValue {
        switch type {
        case .state: ["condition": "state", "entity_id": "", "state": ""]
        case .zone: ["condition": "zone", "entity_id": "", "zone": ""]
        case .template: ["condition": "template", "value_template": ""]
        case .and, .or, .not: ["condition": .string(type.rawValue), "conditions": []]
        case .device: ["condition": "device", "device_id": "", "domain": "", "entity_id": ""]
        case .trigger: ["condition": "trigger", "id": ""]
        case .numericState: ["condition": "numeric_state", "entity_id": ""]
        case .time, .sun, .platform, .unknown: ["condition": .string(type.rawValue)]
        }
    }

    public static func new(action type: AutomationActionType) -> HADashboardValue {
        switch type {
        case .service: ["action": "", "data": .object([:])]
        case .delay: ["delay": ["hours": 0, "minutes": 0, "seconds": 0]]
        case .waitTemplate: ["wait_template": "", "continue_on_timeout": true]
        case .checkCondition: ["condition": "state", "entity_id": "", "state": ""]
        case .fireEvent: ["event": "", "event_data": .object([:])]
        case .deviceAction: ["device_id": "", "domain": "", "entity_id": ""]
        case .repeat: ["repeat": ["count": 2, "sequence": []]]
        case .choose: ["choose": [["conditions": [], "sequence": []]]]
        case .if: ["if": [], "then": []]
        case .waitForTrigger: ["wait_for_trigger": []]
        case .variables: ["variables": .object([:])]
        case .stop: ["stop": ""]
        case .sequence: ["sequence": []]
        case .parallel: ["parallel": []]
        case .setConversationResponse: ["set_conversation_response": ""]
        case .unknown: .object([:])
        }
    }

    /// The element with the entity, device or area it was opened for
    /// (``AutomationsAddElement/target``): as the `entity_id` of a state trigger or condition, as an
    /// action's `target`. Types that take neither are left as they are.
    public func targeting(_ add: AutomationsAddElement?) -> AutomationElement {
        guard let add, let target = add.target else {
            return self
        }
        var element = self
        switch kind {
        case .trigger where [.state, .numericState].contains(triggerType):
            if let entityId = add.entityId {
                element.set("entity_id", [.string(entityId)])
            }
        case .condition where [.state, .numericState].contains(conditionType):
            if let entityId = add.entityId {
                element.set("entity_id", .string(entityId))
            }
        case .action where actionType == .service:
            element.set("target", target)
        default:
            break
        }
        return element
    }
}
