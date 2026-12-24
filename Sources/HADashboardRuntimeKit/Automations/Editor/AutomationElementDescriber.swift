import Foundation

/// What a row says of its trigger, condition or action when the user gave it no name: the
/// frontend's `describeTrigger`, `describeCondition` and `describeAction`
/// (`src/data/automation_i18n.ts`, `script_i18n.ts`), in the shape most are written in. An element
/// with a name says its name.
public struct AutomationElementDescriber {
    private let strings: AutomationsElementStrings
    private let entityName: (String) -> String
    private let actionName: (String) -> String?
    private let platformName: (AutomationElementKind, String) -> String?
    private let targetName: (AutomationTargetKind, String) -> String?
    private let timeText: (String) -> String

    /// - Parameters:
    ///   - entityName: what an entity is called.
    ///   - actionName: what an action (`light.turn_on`) is called ("Light: Turn on"), when the
    ///     server's words for it are known.
    ///   - platformName: what an integration's own trigger or condition (`light.turned_on`) is
    ///     called, when the server's words for it are known.
    ///   - targetName: what a device, an area, a floor or a label an action acts on is called,
    ///     when the home has it.
    ///   - timeText: a time of day as the configuration writes it ("08:00:00"), as the user reads
    ///     times ("8:00 AM").
    public init(
        strings: AutomationsElementStrings,
        entityName: @escaping (String) -> String,
        actionName: @escaping (String) -> String? = { _ in nil },
        platformName: @escaping (AutomationElementKind, String) -> String? = { _, _ in nil },
        targetName: @escaping (AutomationTargetKind, String) -> String? = { _, _ in nil },
        timeText: @escaping (String) -> String = { $0 }
    ) {
        self.strings = strings
        self.entityName = entityName
        self.actionName = actionName
        self.platformName = platformName
        self.targetName = targetName
        self.timeText = timeText
    }

    /// The describer with the server's words for actions and for integrations' triggers and
    /// conditions (`describeAction`, `describeTrigger`, `describeCondition`).
    public init(
        strings: AutomationsElementStrings,
        words: AutomationServerWords,
        entityName: @escaping (String) -> String,
        domainName: @escaping (String) -> String,
        targetName: @escaping (AutomationTargetKind, String) -> String? = { _, _ in nil },
        timeText: @escaping (String) -> String = { $0 }
    ) {
        self.init(
            strings: strings,
            entityName: entityName,
            actionName: { words.rowActionName($0, domainName: domainName) },
            platformName: { words.platformName(kind: $0, key: $1) },
            targetName: targetName,
            timeText: timeText
        )
    }

    /// What a row says of an element.
    public func describe(_ value: HADashboardValue, kind: AutomationElementKind) -> String {
        let element = AutomationElement(kind: kind, value: value)
        if let alias = element.alias {
            return alias
        }
        switch kind {
        case .trigger: return trigger(element)
        case .condition: return condition(element)
        case .action: return action(element)
        case .unknown: return strings.typeName(kind: kind, type: element.typeKey)
        }
    }

    /// Names of which any one will do: "8:00 AM or 6:00 PM" (`formatListWithOrs`).
    private static func anyOf(_ names: [String]) -> String {
        names.formatted(.list(type: .or))
    }

    private func entities(_ value: HADashboardValue?) -> String {
        let names = (value?.stringArrayValue ?? []).map(entityName)
        return names.isEmpty ? "…" : ListFormatter.localizedString(byJoining: names)
    }

    /// What is written in a field, of which any one will do.
    private func words(_ value: HADashboardValue?) -> String? {
        let values = Self.written(value)
        return values.isEmpty ? nil : Self.anyOf(values)
    }

    /// What is written in a field, all of it: "a and b".
    private func names(_ value: HADashboardValue?) -> String? {
        let values = Self.written(value)
        return values.isEmpty ? nil : ListFormatter.localizedString(byJoining: values)
    }

    /// A field left empty is nothing to say: a new trigger's event has no type yet.
    private static func written(_ value: HADashboardValue?) -> [String] {
        (value?.stringArrayValue ?? []).filter { !$0.isEmpty }
    }

    /// The days in the order of the week, whichever order they were chosen in.
    private func weekdays(_ value: HADashboardValue?) -> String? {
        let chosen = value?.stringArrayValue ?? []
        let week = BackupDay.allCases.map(\.rawValue)
        let days = week.filter(chosen.contains) + chosen.filter { !week.contains($0) }
        return days.isEmpty ? nil : Self.anyOf(days.map { strings.optionLabels["weekday.\($0)"] ?? $0 })
    }

    /// A time as written: one of the day, or the entity whose state is one.
    private func time(_ written: String) -> String {
        AutomationTime.isEntity(written) ? entityName(written) : timeText(written)
    }

    /// A time a trigger waits for, which can be some while from an entity's.
    private func time(at value: HADashboardValue) -> String {
        if let written = value.stringValue {
            return time(written)
        }
        guard let entity = value["entity_id"]?.stringValue.map(entityName) else {
            return "…"
        }
        return AutomationDuration.text(value["offset"]).map { strings.timeOffset(entity, $0) } ?? entity
    }

    private func timeCondition(_ value: HADashboardValue) -> String {
        let after = value["after"]?.stringValue
        var before = value["before"]?.stringValue
        // Every day is no condition.
        let days = value["weekday"]?.stringArrayValue ?? []
        let weekdays = days.count < 7 ? weekdays(value["weekday"]) : nil
        guard after != nil || before != nil || weekdays != nil else {
            return strings.typeName(kind: .condition, type: AutomationConditionType.time.rawValue)
        }
        if let after, let end = before.flatMap(AutomationTime.seconds) {
            if end == 0 {
                // Until midnight is until the day ends, which goes without saying.
                before = nil
            } else if let start = AutomationTime.seconds(after), start > end, let before {
                return strings.timeOutside(time(after), time(before), weekdays)
            }
        }
        return strings.timeBetween(after.map(time), before.map(time), weekdays)
    }

    private func sunEvent(_ value: HADashboardValue?) -> String? {
        value?.stringValue.map { strings.optionLabels["sun_event.\($0)"]?.lowercased() ?? $0 }
    }

    private func trigger(_ element: AutomationElement) -> String {
        let value = element.value
        switch element.triggerType {
        case .state:
            return strings.stateChanged(
                entities(value["entity_id"]),
                words(value["from"]),
                words(value["to"]),
                AutomationDuration.text(value["for"])
            )
        case .numericState:
            return strings.numericStateCrossed(
                entities(value["entity_id"]),
                value["above"]?.stringValue,
                value["below"]?.stringValue
            )
        case .time:
            let times = (value["at"]?.arrayValue ?? value["at"].map { [$0] } ?? []).map(time(at:))
            return strings.timeIs(times.isEmpty ? "…" : Self.anyOf(times), weekdays(value["weekday"]))
        case .timePattern:
            return strings.timePattern
        case .sun:
            let offset = AutomationDuration.text(value["offset"])
            return value["event"]?.stringValue == "sunset" ? strings.sunSets(offset) : strings.sunRises(offset)
        case .zone:
            let entity = entities(value["entity_id"])
            let zone = entities(value["zone"])
            return value["event"]?.stringValue == "leave" ? strings.zoneLeft(entity, zone) : strings.zoneEntered(
                entity,
                zone
            )
        case .event:
            return strings.eventFired(words(value["event_type"]) ?? "…")
        case .template:
            return strings.templateTrue
        case .homeassistant:
            return value["event"]?.stringValue == "shutdown" ? strings.homeAssistantShutDown : strings
                .homeAssistantStarted
        case .webhook:
            return strings.webhookReceived
        case .mqtt:
            return strings.mqttReceived
        case .tag:
            return strings.tagScanned
        case .calendar:
            return strings.calendarEvent(value["event"]?.stringValue != "end")
        case .conversation:
            return strings.sentenceSaid(value["command"]?.stringArrayValue?.first.flatMap { $0.isEmpty ? nil : $0 })
        case .persistentNotification:
            return strings.notificationUpdated
        case .geoLocation:
            return strings.geoLocation(
                value["source"]?.stringValue ?? "…",
                value["event"]?.stringValue != "leave",
                entities(value["zone"])
            )
        case .list:
            return strings.anyTrigger(element.list("triggers").count)
        case .device:
            return device(value, kind: .trigger)
        case .platform, .unknown:
            return platform(element)
        }
    }

    private func condition(_ element: AutomationElement) -> String {
        let value = element.value
        switch element.conditionType {
        case .state:
            return strings.stateIs(
                entities(value["entity_id"]),
                words(value["state"]) ?? "…",
                AutomationDuration.text(value["for"])
            )
        case .numericState:
            return strings.numericStateIs(
                entities(value["entity_id"]),
                value["above"]?.stringValue,
                value["below"]?.stringValue
            )
        case .time:
            return timeCondition(value)
        case .sun:
            return strings.sunBetween(sunEvent(value["after"]), sunEvent(value["before"]))
        case .zone:
            return strings.inZone(entities(value["entity_id"]), entities(value["zone"]))
        case .template:
            return strings.templateRendersTrue
        case .trigger:
            return strings.triggeredBy(names(value["id"]) ?? "…")
        case .and:
            return strings.allMatch(element.list("conditions").count)
        case .or:
            return strings.anyMatch(element.list("conditions").count)
        case .not:
            return strings.noneMatch(element.list("conditions").count)
        case .device:
            return device(value, kind: .condition)
        case .platform, .unknown:
            return platform(element)
        }
    }

    private func action(_ element: AutomationElement) -> String {
        let value = element.value
        switch element.actionType {
        case .service:
            guard let id = value["action"]?.stringValue, !id.isEmpty else {
                return strings.performAction
            }
            return strings.performNamed(actionName(id) ?? id, targets(value["target"]))
        case .delay:
            return strings.delayFor(AutomationDuration.text(value["delay"]) ?? "0:00:00")
        case .waitTemplate:
            return strings.waitForTemplate
        case .waitForTrigger:
            return strings.waitForTriggers(element.list("wait_for_trigger").count)
        case .checkCondition:
            return strings.test(describe(value, kind: .condition))
        case .fireEvent:
            return strings.fireEvent(value["event"]?.stringValue ?? "")
        case .deviceAction:
            return device(value, kind: .action)
        case .repeat:
            let options = value["repeat"]
            if let count = options?["count"]?.stringValue {
                return strings.repeatCount(count)
            }
            if options?["while"] != nil {
                return strings.repeatWhile
            }
            if options?["until"] != nil {
                return strings.repeatUntil
            }
            return strings.repeatForEach
        case .choose:
            return strings.chooseBetween(element.list("choose").count)
        case .if:
            return value["else"] == nil ? strings.ifThen : strings.ifThenElse
        case .variables:
            return strings
                .defineVariables((value["variables"]?.objectValue ?? [:]).keys.sorted().joined(separator: ", "))
        case .stop:
            return strings.stop(value["stop"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 })
        case .sequence:
            return strings.runInSequence(element.list("sequence").count)
        case .parallel:
            return strings.runInParallel(element.list("parallel").count)
        case .setConversationResponse:
            return strings.setResponse(value["set_conversation_response"]?.stringValue ?? "")
        case .unknown:
            return strings.typeName(kind: .action, type: "unknown")
        }
    }

    /// What an action acts on: its entities by name, and how many devices, areas, floors and
    /// labels beside them, by their ids.
    private func targets(_ target: HADashboardValue?) -> String? {
        guard let target = target?.objectValue else {
            return nil
        }
        var names: [String] = []
        for id in target["entity_id"]?.stringArrayValue ?? [] {
            names.append(id == "all" ? strings.everyEntity : entityName(id))
        }
        for kind in AutomationTargetKind.allCases where kind != .entity && kind != .unknown {
            names.append(contentsOf: (target[kind.rawValue]?.stringArrayValue ?? []).map { targetName(kind, $0) ?? $0 })
        }
        return names.isEmpty ? nil : ListFormatter.localizedString(byJoining: names)
    }

    /// A device's element: its type in words (`turned_on` → "turned on") and the entity it is about.
    private func device(_ value: HADashboardValue, kind: AutomationElementKind) -> String {
        let type = [value["type"]?.stringValue, value["subtype"]?.stringValue]
            .compactMap { $0 }
            .joined(separator: " ")
            .replacingOccurrences(of: "_", with: " ")
        let subject = value["entity_id"]?.stringValue.flatMap { $0.contains(".") ? entityName($0) : nil } ?? ""
        let text = strings.deviceElement(type.leadingCapitalized, subject)
        return text.isEmpty ? strings.typeName(kind: kind, type: "device") : text
    }

    /// An integration's own trigger or condition, by its name and what it is about.
    private func platform(_ element: AutomationElement) -> String {
        let name = platformName(element.kind, element.typeKey)
            ?? strings.typeName(kind: element.kind, type: element.typeKey)
        return strings.performNamed(name, targets(element.value["target"]))
    }
}
