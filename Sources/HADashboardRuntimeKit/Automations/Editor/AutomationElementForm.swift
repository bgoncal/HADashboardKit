import Foundation

/// The form of a trigger, condition or action whose fields are plain values: which fields, each
/// with the selector that edits it, as the frontend's editor for the type lays them out
/// (`panels/config/automation/trigger/types/*`, `condition/types/*`, `action/types/*`). The form
/// edits the element's own keys, so what it does not show stays as written.
///
/// The parts of an element that are lists of other elements (an `and`'s conditions, a `choose`'s
/// options) are not fields: the editor draws them as lists.
public enum AutomationElementForm {
    /// The fields of an element's form, in order. Empty for an element that has none, or whose
    /// editor is drawn another way (an action to perform, a device's, a building block).
    public static func fields(for element: AutomationElement) -> [HADashboardFormField] {
        HADashboardFormField.fields(.array(schema(for: element)))
    }

    private static func schema(for element: AutomationElement) -> [HADashboardValue] {
        let value = element.value
        switch element.kind {
        case .trigger: return trigger(element.triggerType, value)
        case .condition: return condition(element.conditionType, value)
        case .action: return action(element.actionType, value)
        case .unknown: return []
        }
    }

    // MARK: Fields

    private static func field(
        _ name: String,
        _ selector: HADashboardValue,
        required: Bool = false
    ) -> HADashboardValue {
        ["name": .string(name), "selector": selector, "required": .bool(required)]
    }

    private static let text: HADashboardValue = ["text": .object([:])]
    /// A text a machine reads as it is typed: an event's type, a topic, an id, a time pattern, a
    /// variable's name. The keyboard neither capitalises nor corrects it (`autocomplete` off, as
    /// the selector's field is told).
    private static let identifier: HADashboardValue = ["text": ["autocomplete": "off"]]

    /// The selector of a field that takes an identifier, for the forms drawn by hand.
    public static let identifierSelector: HADashboardSelector = .init(identifier) ?? .template
    private static let template: HADashboardValue = ["template": .object([:])]
    private static let object: HADashboardValue = ["object": .object([:])]
    private static let boolean: HADashboardValue = ["boolean": .object([:])]
    private static let time: HADashboardValue = ["time": .object([:])]
    private static let duration: HADashboardValue = ["duration": .object([:])]
    private static let signedDuration: HADashboardValue = ["duration": ["allow_negative": true]]

    private static func entity(_ domains: [String] = [], multiple: Bool = false) -> HADashboardValue {
        var options: [String: HADashboardValue] = ["multiple": .bool(multiple)]
        if !domains.isEmpty {
            options["filter"] = [["domain": .array(domains.map(HADashboardValue.string))]]
        }
        return ["entity": .object(options)]
    }

    private static func select(_ options: [String], multiple: Bool = false, key: String) -> HADashboardValue {
        [
            "select": [
                "options": .array(options.map(HADashboardValue.string)),
                "multiple": .bool(multiple),
                "translation_key": .string(key),
                "mode": multiple ? "list" : "dropdown",
            ],
        ]
    }

    private static func isList(_ value: HADashboardValue?) -> Bool {
        value?.arrayValue != nil
    }

    private static func entityIds(_ value: HADashboardValue) -> HADashboardValue {
        .array((value["entity_id"]?.stringArrayValue ?? []).prefix(1).map(HADashboardValue.string))
    }

    private static func attribute(_ value: HADashboardValue) -> HADashboardValue {
        field("attribute", ["attribute": ["entity_id": entityIds(value)]])
    }

    private static func state(_ name: String, _ value: HADashboardValue, required: Bool = false) -> HADashboardValue {
        var options: [String: HADashboardValue] = [
            "entity_id": entityIds(value),
            "multiple": .bool(isList(value[name])),
        ]
        options["attribute"] = value["attribute"]
        return field(name, ["state": .object(options)], required: required)
    }

    /// A limit that is a number, or the entity whose state is the limit.
    private static func limit(_ name: String, _ value: HADashboardValue) -> HADashboardValue {
        if case .string = value[name], value[name]?.doubleValue == nil {
            return field(name, entity(["input_number", "number", "sensor"]))
        }
        return field(name, ["number": ["mode": "box", "step": "any"]])
    }

    /// A duration, or the template that gives one.
    private static func period(_ name: String, _ value: HADashboardValue, signed: Bool = false) -> HADashboardValue {
        if let written = value[name]?.stringValue, written.contains("{{") || written.contains("{%") {
            return field(name, template)
        }
        return field(name, signed ? signedDuration : duration)
    }

    private static let weekdays = ["mon", "tue", "wed", "thu", "fri", "sat", "sun"]

    // MARK: Types

    private static func trigger(_ type: AutomationTriggerType, _ value: HADashboardValue) -> [HADashboardValue] {
        switch type {
        case .state:
            return [
                field("entity_id", entity(multiple: true), required: true),
                attribute(value), state("from", value), state("to", value), period("for", value),
            ]
        case .numericState:
            return [
                field("entity_id", entity(multiple: true), required: true),
                attribute(value), limit("above", value), limit("below", value),
                field("value_template", template), period("for", value),
            ]
        case .time:
            // One fixed time has the time field; an entity, an offset or several are written out.
            let at: HADashboardValue = value["at"].map { written in
                if case .string = written {
                    return written.stringValue?.contains(".") == true ? entity(["input_datetime", "sensor"]) : time
                }
                return object
            } ?? time
            return [field("at", at, required: true), field("weekday", select(weekdays, multiple: true, key: "weekday"))]
        case .timePattern:
            return [field("hours", identifier), field("minutes", identifier), field("seconds", identifier)]
        case .sun:
            return [
                field("event", select(["sunrise", "sunset"], key: "sun_event"), required: true),
                period("offset", value, signed: true),
            ]
        case .zone:
            return [
                field(
                    "entity_id",
                    entity(["person", "device_tracker"], multiple: isList(value["entity_id"])),
                    required: true
                ),
                field("zone", entity(["zone"]), required: true),
                field("event", select(["enter", "leave"], key: "zone_event"), required: true),
            ]
        case .event:
            return [field("event_type", identifier, required: true), field("event_data", object)]
        case .template:
            return [field("value_template", template, required: true), period("for", value)]
        case .homeassistant:
            return [field("event", select(["start", "shutdown"], key: "homeassistant_event"), required: true)]
        case .webhook:
            return [
                field("webhook_id", identifier, required: true),
                field("allowed_methods", select(["POST", "PUT", "GET", "HEAD"], multiple: true, key: "method")),
                field("local_only", boolean),
            ]
        case .mqtt:
            return [field("topic", identifier, required: true), field("payload", identifier)]
        case .geoLocation:
            return [
                field("source", identifier, required: true),
                field("zone", entity(["zone"]), required: true),
                field("event", select(["enter", "leave"], key: "zone_event"), required: true),
            ]
        case .tag:
            return [field("tag_id", identifier, required: true), field("device_id", ["device": ["multiple": true]])]
        case .calendar:
            return [
                field("entity_id", entity(["calendar"]), required: true),
                field("event", select(["start", "end"], key: "calendar_event")),
                period("offset", value, signed: true),
            ]
        case .conversation:
            return [field("command", ["text": ["multiple": .bool(isList(value["command"]))]], required: true)]
        case .persistentNotification:
            return [
                field("notification_id", identifier),
                field(
                    "update_type",
                    select(["added", "removed", "current", "updated"], multiple: true, key: "update_type")
                ),
            ]
        case .device, .list, .platform, .unknown:
            return []
        }
    }

    private static func condition(_ type: AutomationConditionType, _ value: HADashboardValue) -> [HADashboardValue] {
        switch type {
        case .state:
            return [
                field("entity_id", entity(multiple: isList(value["entity_id"])), required: true),
                attribute(value), state("state", value, required: true), period("for", value),
            ]
        case .numericState:
            return [
                field("entity_id", entity(multiple: isList(value["entity_id"])), required: true),
                attribute(value), limit("above", value), limit("below", value), field("value_template", template),
            ]
        case .time:
            return [
                field("after", time), field("before", time),
                field("weekday", select(weekdays, multiple: true, key: "weekday")),
            ]
        case .sun:
            return [
                field("after", select(["sunrise", "sunset"], key: "sun_event")),
                period("after_offset", value, signed: true),
                field("before", select(["sunrise", "sunset"], key: "sun_event")),
                period("before_offset", value, signed: true),
            ]
        case .zone:
            return [
                field(
                    "entity_id",
                    entity(["person", "device_tracker"], multiple: isList(value["entity_id"])),
                    required: true
                ),
                field("zone", entity(["zone"], multiple: isList(value["zone"])), required: true),
            ]
        case .template:
            return [field("value_template", template, required: true)]
        case .trigger:
            return [field("id", ["text": ["multiple": .bool(isList(value["id"]))]], required: true)]
        case .and, .or, .not, .device, .platform, .unknown:
            return []
        }
    }

    private static func action(_ type: AutomationActionType, _ value: HADashboardValue) -> [HADashboardValue] {
        switch type {
        case .delay:
            return [period("delay", value)]
        case .waitTemplate:
            return [
                field("wait_template", template, required: true), period("timeout", value),
                field("continue_on_timeout", boolean),
            ]
        case .waitForTrigger:
            return [period("timeout", value), field("continue_on_timeout", boolean)]
        case .fireEvent:
            return [field("event", identifier, required: true), field("event_data", object)]
        case .variables:
            return [field("variables", object, required: true)]
        case .stop:
            return [field("stop", text), field("response_variable", identifier), field("error", boolean)]
        case .setConversationResponse:
            return [field("set_conversation_response", template, required: true)]
        case .service, .checkCondition, .deviceAction, .repeat, .choose, .if, .sequence, .parallel, .unknown:
            return []
        }
    }
}
