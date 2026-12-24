import Foundation

/// The words of the triggers, conditions and actions: what each type is called, what its fields
/// are called, and how a row describes one. English by default, as the frontend writes them
/// (`ui.panel.config.automation.editor.triggers.type.*`, `…conditions.type.*`, `…actions.type.*`).
///
/// The tables are keyed the way the frontend's strings are, so a host translates them from the
/// same keys.
public struct AutomationsElementStrings: Sendable {
    /// What each trigger type is called, by its `trigger`.
    public var triggerTypes: [String: String] = [
        "calendar": "Calendar", "device": "Device", "event": "Manual event received",
        "geo_location": "Geolocation", "state": "State changed", "homeassistant": "Home Assistant", "mqtt": "MQTT",
        "numeric_state": "Numeric state crossed threshold", "persistent_notification": "Persistent notification",
        "sun": "Sun", "conversation": "Sentence", "tag": "Tag", "template": "Template", "time": "Time",
        "time_pattern": "Time pattern", "webhook": "Webhook", "zone": "Zone", "list": "List",
    ]
    /// What each condition type is called, by its `condition`.
    public var conditionTypes: [String: String] = [
        "and": "And", "device": "Device", "not": "Not", "numeric_state": "Numeric state", "or": "Or",
        "state": "State", "sun": "Sun", "template": "Template", "time": "Time", "trigger": "Triggered by",
        "zone": "Zone",
    ]
    /// What each action type is called, by the frontend's key for it.
    public var actionTypes: [String: String] = [
        "service": "Perform action", "delay": "Wait for time to pass (delay)",
        "wait_template": "Wait for a template", "wait_for_trigger": "Wait for a trigger", "condition": "Condition",
        "event": "Fire manual event", "device_id": "Device", "repeat": "Repeat", "choose": "Choose",
        "if": "If-then", "stop": "Stop", "sequence": "Run in sequence", "parallel": "Run in parallel",
        "variables": "Define variables", "set_conversation_response": "Set conversation response",
        "unknown": "Unknown",
    ]
    /// What a field is called, by `<kind>.<type>.<field>`, and for a field every type names alike
    /// by `*.<field>`.
    public var fieldLabels: [String: String] = [
        "*.entity_id": "Entity", "*.attribute": "Attribute (optional)", "*.for": "For at least",
        "*.value_template": "Value template", "*.above": "Above", "*.below": "Below", "*.offset": "Offset",
        "*.event": "Event", "*.zone": "Zone", "*.weekday": "Days of the week", "*.timeout": "Timeout (optional)",
        "*.continue_on_timeout": "Continue on timeout", "*.device_id": "Device",
        "trigger.state.from": "From (optional)", "trigger.state.to": "To (optional)",
        "trigger.time.at": "At time", "trigger.time_pattern.hours": "Hours",
        "trigger.time_pattern.minutes": "Minutes", "trigger.time_pattern.seconds": "Seconds",
        "trigger.zone.entity_id": "Entity with location", "trigger.event.event_type": "Event type",
        "trigger.event.event_data": "Event data", "trigger.webhook.webhook_id": "Webhook ID",
        "trigger.webhook.allowed_methods": "Allowed methods",
        "trigger.webhook.local_only": "Only accessible from the local network", "trigger.mqtt.topic": "Topic",
        "trigger.mqtt.payload": "Payload (optional)", "trigger.geo_location.source": "Source",
        "trigger.tag.tag_id": "Tag", "trigger.calendar.entity_id": "Calendar",
        "trigger.conversation.command": "Sentence",
        "trigger.persistent_notification.notification_id": "Notification ID",
        "trigger.persistent_notification.update_type": "Update type",
        "condition.state.state": "State", "condition.state.for": "Duration", "condition.time.after": "After",
        "condition.time.before": "Before", "condition.sun.after": "After", "condition.sun.before": "Before",
        "condition.sun.after_offset": "After offset (optional)",
        "condition.sun.before_offset": "Before offset (optional)", "condition.zone.entity_id": "Entity with location",
        "condition.trigger.id": "Trigger",
        "action.delay.delay": "Duration", "action.wait_template.wait_template": "Wait template",
        "action.event.event": "Event", "action.event.event_data": "Event data",
        "action.variables.variables": "Variables", "action.stop.stop": "Reason for stopping",
        "action.stop.response_variable": "Response variable", "action.stop.error": "Stop to indicate an error",
        "action.set_conversation_response.set_conversation_response": "Response",
        "action.service.action": "Action", "action.service.target": "Targets", "action.service.data": "Action data",
        "action.service.response_variable": "Response variable",
        "action.repeat.type": "Repeat type", "action.repeat.count": "Count", "action.repeat.for_each": "For each",
    ]
    /// What a field's choices are called, by `<group>.<value>`.
    public var optionLabels: [String: String] = [
        "weekday.mon": "Monday", "weekday.tue": "Tuesday", "weekday.wed": "Wednesday", "weekday.thu": "Thursday",
        "weekday.fri": "Friday", "weekday.sat": "Saturday", "weekday.sun": "Sunday",
        "sun_event.sunrise": "Sunrise", "sun_event.sunset": "Sunset", "zone_event.enter": "Enter",
        "zone_event.leave": "Leave", "homeassistant_event.start": "Start",
        "homeassistant_event.shutdown": "Shutdown", "calendar_event.start": "Event start",
        "calendar_event.end": "Event end", "update_type.added": "added", "update_type.removed": "removed",
        "update_type.current": "current", "update_type.updated": "updated",
        "repeat.count": "Repeat multiple times", "repeat.while": "Repeat while", "repeat.until": "Repeat until",
        "repeat.for_each": "Repeat for each",
        "behavior_trigger.each": "Each", "behavior_trigger.first": "First", "behavior_trigger.all": "All",
        "behavior_condition.any": "Any", "behavior_condition.all": "All",
    ]
    /// `triggers.type.time_pattern.help`.
    public var timePatternHelp = "Prefix the value with \"/\" to match whenever the value is divisible by that number. "
        + "Use \"*\" to match any value."
    /// `triggers.type.webhook.webhook_id_helper`.
    public var webhookIdHelp = "Treat this ID like a password: keep it secret and make it hard to guess."
    /// `actions.type.service.has_optional_response`.
    public var responseVariableHelp = "This action can return a response, if you want to use the response, enter the "
        + "name of a variable the response will be saved in"

    /// The entry of the "add" menu that lists what the integrations offer. The frontend lists
    /// them in its own dialog, so the word is this package's.
    public var fromIntegrations = "From an integration…"
    /// What an integration's own trigger or condition acts on.
    public var platformTarget = "Targets"

    // MARK: Building blocks

    /// `actions.type.choose.option`.
    public var chooseOption: @Sendable (_ number: Int) -> String = { "Option \($0)" }
    /// `actions.type.choose.add_option`.
    public var addOption = "Add option"
    /// `actions.type.choose.remove_option`.
    public var removeOption = "Remove option"
    /// `actions.type.choose.conditions`.
    public var chooseConditions = "Conditions"
    /// `actions.type.choose.sequence`.
    public var chooseSequence = "Actions"
    /// `actions.type.choose.default`.
    public var chooseDefault = "Default actions"
    /// `actions.type.if.if`.
    public var ifHeader = "If"
    /// `actions.type.if.then`.
    public var thenHeader = "Then"
    /// `actions.type.if.else`.
    public var elseHeader = "Else"
    /// `actions.type.repeat.sequence`.
    public var repeatSequence = "Actions"
    /// `actions.type.repeat.type.while.conditions`, `until.conditions`.
    public var repeatConditions = "Conditions"
    /// The triggers a "wait for a trigger" action waits for, and a trigger list's own.
    public var triggers = "Triggers"
    /// The conditions an and, or, not holds.
    public var conditions = "Conditions"
    /// The actions a sequence or parallel block holds.
    public var actions = "Actions"
    /// `actions.type.wait_template.on_complete`-like headers of what follows a wait.
    public var onComplete = "On complete"
    public var onTimeout = "On timeout"

    // MARK: Devices

    /// `triggers.type.device.trigger`.
    public var deviceTrigger = "Trigger"
    /// `conditions.type.device.condition`.
    public var deviceCondition = "Condition"
    /// `actions.type.device_id.action`.
    public var deviceAction = "Action"
    /// `ui.panel.config.devices.automation.*.no_*`: a device that offers nothing of the kind.
    public var deviceOffersNone = "This device has nothing of this kind."
    /// `editor.errors.device_required`.
    public var deviceRequired = "Choose a device."

    // MARK: How a row describes its element

    /// `triggers.type.state.description`, simplified to its usual shape.
    public var stateChanged: @Sendable (_ entity: String, _ from: String?, _ to: String?, _ period: String?)
        -> String = { entity, from, to, period in
            "When \(entity) changes" + (from.map { " from \($0)" } ?? "") + (to.map { " to \($0)" } ?? "")
                + (period.map { " for \($0)" } ?? "")
        }

    public var numericStateCrossed: @Sendable (_ entity: String, _ above: String?, _ below: String?) -> String = {
        entity, above, below in
        switch (above, below) {
        case let (above?, below?): "When \(entity) is above \(above) and below \(below)"
        case let (above?, nil): "When \(entity) is above \(above)"
        case let (nil, below?): "When \(entity) is below \(below)"
        case (nil, nil): "When the numeric state of \(entity) changes"
        }
    }

    /// `triggers.type.time.description.full`.
    public var timeIs: @Sendable (_ time: String, _ weekdays: String?) -> String = { time, weekdays in
        "When the time is equal to \(time)" + (weekdays.map { " on \($0)" } ?? "")
    }

    /// `triggers.type.time.offset_by`, after the entity whose time it is.
    public var timeOffset: @Sendable (_ time: String, _ offset: String) -> String = { "\($0) offset by \($1)" }

    /// `triggers.type.time_pattern.description.initial`.
    public var timePattern = "When a time pattern matches"
    /// `triggers.type.sun.description.rises`, `sets`.
    public var sunRises: @Sendable (_ offset: String?) -> String = {
        "When the sun rises" + ($0.map { " offset by \($0)" } ?? "")
    }

    public var sunSets: @Sendable (_ offset: String?) -> String = {
        "When the sun sets" + ($0.map { " offset by \($0)" } ?? "")
    }

    /// `triggers.type.zone.description.full`.
    public var zoneEntered: @Sendable (_ entity: String, _ zone: String) -> String = { "When \($0) enters \($1) zone" }
    public var zoneLeft: @Sendable (_ entity: String, _ zone: String) -> String = { "When \($0) leaves \($1) zone" }
    /// `triggers.type.event.description.full`.
    public var eventFired: @Sendable (_ type: String) -> String = { "When \($0) event is fired" }
    /// `triggers.type.template.description.full`.
    public var templateTrue = "When a template changes from false to true"
    /// `triggers.type.homeassistant.description.started`, `shutdown`.
    public var homeAssistantStarted = "When Home Assistant is started"
    public var homeAssistantShutDown = "When Home Assistant is shut down"
    /// `triggers.type.webhook.description.full`.
    public var webhookReceived = "When a Webhook payload has been received"
    /// `triggers.type.mqtt.description.full`.
    public var mqttReceived = "When an MQTT message has been received"
    /// `triggers.type.tag.description.full`.
    public var tagScanned = "When a tag is scanned"
    /// `triggers.type.calendar.description.full`, simplified.
    public var calendarEvent: @Sendable (_ starts: Bool) -> String = {
        "When a calendar event \($0 ? "starts" : "ends")"
    }

    /// `triggers.type.conversation.description.empty`, `single`.
    public var sentenceSaid: @Sendable (_ sentence: String?) -> String = {
        $0.map { "When the sentence '\($0)' is said" } ?? "When a sentence is said"
    }

    /// `triggers.type.persistent_notification.description.full`.
    public var notificationUpdated = "When a persistent notification is updated"
    /// `triggers.type.geo_location.description.full`, simplified.
    public var geoLocation: @Sendable (_ source: String, _ enters: Bool, _ zone: String) -> String = {
        "When \($0) \($1 ? "enters" : "leaves") \($2) zone"
    }

    /// `triggers.type.list.description.full`.
    public var anyTrigger: @Sendable (_ count: Int) -> String = {
        $0 == 0 ? "When any trigger matches" : "When any of \($0) \($0 == 1 ? "trigger" : "triggers") triggers"
    }

    /// A device's trigger, condition or action, named by its type and what it is about.
    public var deviceElement: @Sendable (_ type: String, _ subject: String) -> String = {
        "\($0) \($1)".trimmingCharacters(in: .whitespaces)
    }

    /// `conditions.type.state.description`, simplified.
    public var stateIs: @Sendable (_ entity: String, _ state: String, _ period: String?) -> String = {
        "If \($0) is \($1)" + ($2.map { " for \($0)" } ?? "")
    }

    public var numericStateIs: @Sendable (_ entity: String, _ above: String?, _ below: String?) -> String = {
        entity, above, below in
        switch (above, below) {
        case let (above?, below?): "If \(entity) is above \(above) and below \(below)"
        case let (above?, nil): "If \(entity) is above \(above)"
        case let (nil, below?): "If \(entity) is below \(below)"
        case (nil, nil): "If the numeric state of \(entity) matches"
        }
    }

    /// `conditions.type.time.description.full`, simplified.
    public var timeBetween: @Sendable (_ after: String?, _ before: String?, _ weekdays: String?) -> String = {
        after, before, weekdays in
        let time: String? = switch (after, before) {
        case let (after?, before?): "the time is after \(after) and before \(before)"
        case let (after?, nil): "the time is after \(after)"
        case let (nil, before?): "the time is before \(before)"
        case (nil, nil): nil
        }
        let day = weekdays.map { "the day is \($0)" }
        return "If " + ([time, day].compactMap { $0 }.joined(separator: " and "))
    }

    /// `conditions.type.time.description.full` of a time that runs over midnight (`after_before_or`).
    public var timeOutside: @Sendable (_ after: String, _ before: String, _ weekdays: String?) -> String = {
        after, before, weekdays in
        "If the time is after \(after) or before \(before)" + (weekdays.map { " and the day is \($0)" } ?? "")
    }

    /// `conditions.type.sun.description.with_before`…, simplified.
    public var sunBetween: @Sendable (_ after: String?, _ before: String?) -> String = { after, before in
        "If" + (after.map { " after \($0)" } ?? "") + (before.map { " before \($0)" } ?? "")
    }

    /// `conditions.type.zone.description.full`.
    public var inZone: @Sendable (_ entity: String, _ zone: String) -> String = { "If \($0) is in \($1) zone" }
    /// `conditions.type.template.description.full`.
    public var templateRendersTrue = "If template renders a value equal to true"
    /// `conditions.type.trigger.description.full`.
    public var triggeredBy: @Sendable (_ ids: String) -> String = { "If triggered by \($0)" }
    /// `conditions.type.and.description.*`.
    public var allMatch: @Sendable (_ count: Int) -> String = {
        $0 == 0 ? "If multiple conditions match" : "If \($0) \($0 == 1 ? "condition matches" : "conditions match")"
    }

    /// `conditions.type.or.description.*`.
    public var anyMatch: @Sendable (_ count: Int) -> String = {
        $0 == 0 ? "If any condition matches" : "If any of \($0) \($0 == 1 ? "condition" : "conditions") matches"
    }

    /// `conditions.type.not.description.*`.
    public var noneMatch: @Sendable (_ count: Int) -> String = {
        switch $0 {
        case 0: "If no condition matches"
        case 1: "If 1 condition does not match"
        default: "If none of \($0) conditions match"
        }
    }

    /// `actions.type.service.description.service`.
    public var performAction = "Perform an action"
    /// "Perform action 'Light: Turn on' on Kitchen", as the frontend names an action and its targets.
    public var performNamed: @Sendable (_ action: String, _ targets: String?) -> String = { action, targets in
        targets.map { "\(action) on \($0)" } ?? action
    }

    /// `actions.type.delay.description.full`.
    public var delayFor: @Sendable (_ duration: String) -> String = { "Delay \($0)" }
    /// `actions.type.wait_template.description.full`.
    public var waitForTemplate = "Wait for a template to evaluate to true"
    /// `actions.type.wait_for_trigger.description.wait_for_triggers`, simplified.
    public var waitForTriggers: @Sendable (_ count: Int) -> String = {
        $0 <= 1 ? "Wait for a trigger" : "Wait for multiple triggers"
    }

    /// `actions.type.event.description.full`.
    public var fireEvent: @Sendable (_ name: String) -> String = { "Manually fire event \($0)" }
    /// `actions.type.repeat.description.*`, simplified.
    public var repeatCount: @Sendable (_ count: String) -> String = { "Repeat an action \($0) times" }
    public var repeatWhile = "Repeat an action while a condition matches"
    public var repeatUntil = "Repeat an action until a condition matches"
    public var repeatForEach = "Repeat an action for every item"
    /// `actions.type.choose.description.*`.
    public var chooseBetween: @Sendable (_ count: Int) -> String = {
        $0 <= 1 ? "Choose an option" : "Choose between \($0) options"
    }

    /// `actions.type.if.description.if`, `if_else`.
    public var ifThen = "Conditionally execute an action"
    public var ifThenElse = "Conditionally execute an action and default to another action"
    /// `actions.type.stop.description.full`.
    public var stop: @Sendable (_ reason: String?) -> String = { "Stop" + ($0.map { " because: \($0)" } ?? "") }
    /// `actions.type.sequence.description.full`.
    public var runInSequence: @Sendable (_ count: Int) -> String = {
        "Run \($0) \($0 == 1 ? "action" : "actions") in sequence"
    }

    /// `actions.type.parallel.description.full`.
    public var runInParallel: @Sendable (_ count: Int) -> String = {
        "Run \($0) \($0 == 1 ? "action" : "actions") in parallel"
    }

    /// `actions.type.variables.description.full`.
    public var defineVariables: @Sendable (_ names: String) -> String = { "Define variables \($0)" }
    /// `actions.type.check_condition.description.full`.
    public var test: @Sendable (_ condition: String) -> String = { "Test: \($0)" }
    /// `actions.type.set_conversation_response.description.full`.
    public var setResponse: @Sendable (_ response: String) -> String = { "Set response of conversation to '\($0)'" }
    /// `actions.type.service.description.target_every_entity`.
    public var everyEntity = "every entity"

    public init() {}

    /// What a field of an element's form is called: the type's own word for it, else the one every
    /// type shares, else its key.
    public func fieldLabel(kind: AutomationElementKind, type: String, field: String) -> String {
        fieldLabels["\(kind.rawValue).\(type).\(field)"] ?? fieldLabels["*.\(field)"] ?? field
    }

    /// What a type is called: its word, else its own name (an integration's `light.turned_on`).
    public func typeName(kind: AutomationElementKind, type: String) -> String {
        let name: String? = switch kind {
        case .trigger: triggerTypes[type]
        case .condition: conditionTypes[type]
        case .action: actionTypes[type]
        case .unknown: nil
        }
        return name ?? type
    }
}
