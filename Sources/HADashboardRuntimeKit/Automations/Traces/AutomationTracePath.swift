import Foundation

/// How a trace's paths (`trigger/0`, `action/1/choose/0/sequence/0`) are read against the
/// configuration the run was traced on: the functions of the frontend's `data/trace.ts`.
public enum AutomationTracePath {
    /// Whether a path is the trigger's: `trigger` alone for a run started by hand.
    public static func isTrigger(_ path: String) -> Bool {
        path == "trigger" || path.hasPrefix("trigger/")
    }

    /// The kind of element a path's top part names: a trigger, a condition, or an action (a
    /// script's `sequence` among them).
    public static func kind(of path: String) -> AutomationElementKind {
        switch path.split(separator: "/").first {
        case "trigger": .trigger
        case "condition": .condition
        default: .action
        }
    }

    /// What a path leads to in a configuration: the frontend's `getDataFromPath`. `nil` when the
    /// path leads to nothing that is written.
    ///
    /// - Throws: ``AutomationTracePathError`` when the path cannot be followed.
    public static func data(in config: HADashboardValue, at path: String) throws -> HADashboardValue? {
        var result: HADashboardValue? = config
        for raw in path.components(separatedBy: "/") {
            // An empty part reads as zero, as `Number("")` does: a path ending in a slash leads to
            // the first of a list.
            guard let index = raw.isEmpty ? 0 : Int(raw) else {
                guard let current = result else {
                    throw AutomationTracePathError(path: path)
                }
                var next = current[raw]
                if isAbsent(next), raw == "sequence" {
                    continue
                }
                if isAbsent(next) {
                    switch raw {
                    case "trigger": next = current["triggers"]
                    case "condition": next = current["conditions"]
                    case "action": next = current["actions"]
                    default: break
                    }
                }
                result = raw == "trigger" ? .array(flattenTriggers(next)) : next
                continue
            }
            if let list = result?.arrayValue {
                result = list.indices.contains(index) ? list[index] : nil
                continue
            }
            if index != 0 {
                throw AutomationTracePathError(path: path)
            }
        }
        return result
    }

    /// What JavaScript takes for nothing where the frontend writes `!tempResult`.
    private static func isAbsent(_ value: HADashboardValue?) -> Bool {
        switch value {
        case nil, .null, .bool(false), .string(""), .number(0): true
        default: false
        }
    }

    /// The triggers of a list, those of the lists nested in it among them: `flattenTriggers`.
    public static func flattenTriggers(_ triggers: HADashboardValue?) -> [HADashboardValue] {
        guard let triggers, !triggers.isNull else {
            return []
        }
        return (triggers.arrayValue ?? [triggers]).flatMap { trigger -> [HADashboardValue] in
            guard let object = trigger.objectValue else {
                return []
            }
            if let nested = object["triggers"] {
                return flattenTriggers(nested)
            }
            return [trigger]
        }
    }

    /// Follows a path relative to a step's configuration (`choose/0/conditions/1`) to the deepest
    /// configuration it reaches: `getNestedStepConfig`. A template condition written as text is
    /// handed back as that text.
    public static func nestedStepConfig(_ config: HADashboardValue?, path: String) -> HADashboardValue? {
        var current = config
        let parts = path.components(separatedBy: "/")
        for (index, part) in parts.enumerated() {
            guard let detail = current, detail.objectValue != nil || detail.arrayValue != nil else {
                break
            }
            // Each entity of a state condition is traced a level deeper than it is written.
            if part == "entity_id" {
                break
            }
            // The conditions of an `if` are traced as `if/condition/<index>` and written in `if`.
            if part == "condition", index > 0, parts[index - 1] == "if" {
                continue
            }
            let isNumber = !part.isEmpty && part.allSatisfy { $0.isASCII && $0.isNumber }
            // A list written as a single item is traced as index 0.
            if detail.arrayValue == nil, isNumber {
                if part != "0" {
                    break
                }
                continue
            }
            let child: HADashboardValue?
            if let list = detail.arrayValue {
                child = Int(part).flatMap { list.indices.contains($0) ? list[$0] : nil }
            } else {
                child = detail.objectValue?[part]
            }
            guard let child else {
                break
            }
            current = child
        }
        return current
    }

    /// The entity a condition's step such as `entity_id/1` checked: `getTracedEntityId`.
    public static func tracedEntityId(_ config: HADashboardValue?, path: String) -> String? {
        guard let match = path.range(of: #"(?:^|/)entity_id/(\d+)$"#, options: .regularExpression),
              let config, config.objectValue != nil,
              let index = Int(path[match].components(separatedBy: "/").last ?? "") else {
            return nil
        }
        guard let entityIds = config["entity_id"] else {
            return nil
        }
        if let list = entityIds.arrayValue {
            guard list.indices.contains(index), case let .string(entityId) = list[index] else {
                return nil
            }
            return entityId
        }
        if case let .string(entityId) = entityIds {
            return entityId
        }
        return nil
    }

    /// Which of a wait's branches was taken: `on_complete` once its trigger fired or its template
    /// became true, `on_timeout` once it timed out, none while it waits (`waitTakenSlot`).
    public static func waitTakenSlot(action: HADashboardValue, result: HADashboardValue?) -> String? {
        let wait = result?["wait"]
        let completed: Bool
        if action.objectValue?["wait_for_trigger"] != nil {
            // A trigger that fired is an object; `null` while waiting or once timed out.
            completed = wait?["trigger"] != nil
        } else {
            completed = wait?["completed"]?.boolValue == true
        }
        if completed {
            return "on_complete"
        }
        if result?["timeout"]?.boolValue == true || wait?.objectValue?["remaining"] == .number(0) {
            return "on_timeout"
        }
        return nil
    }
}
