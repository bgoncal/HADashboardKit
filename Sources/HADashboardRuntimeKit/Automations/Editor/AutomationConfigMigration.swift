import Foundation

/// Brings a configuration as it was written to the shape the editors edit: the frontend's
/// `normalizeAutomationConfig`, `normalizeScriptConfig`, `migrateAutomationTrigger` and
/// `migrateAutomationAction`. Keys that were renamed take their new name (`trigger` → `triggers`,
/// `platform` → `trigger`, `service` → `action`), what may be one item or a list becomes a list, and
/// what none of this touches is kept as written.
public enum AutomationConfigMigration {
    /// An automation's configuration, and whether a deprecated option was replaced (which the
    /// editor offers to save).
    public static func automation(_ value: HADashboardValue) -> (config: [String: HADashboardValue], deprecated: Bool) {
        var config = value.objectValue ?? [:]
        var deprecated = false
        for (old, new) in [("trigger", "triggers"), ("condition", "conditions"), ("action", "actions")] {
            if let moved = config.removeValue(forKey: old), config[new] == nil {
                config[new] = moved
            }
        }
        if let triggers = config["triggers"] {
            config["triggers"] = trigger(triggers, deprecated: &deprecated)
        }
        if let actions = config["actions"] {
            config["actions"] = action(actions, deprecated: &deprecated)
        }
        for key in ["triggers", "conditions", "actions"] {
            if let value = config[key], !value.isNull, value.arrayValue == nil {
                config[key] = [value]
            }
        }
        return (config, deprecated)
    }

    /// A script's configuration, and whether a deprecated option was replaced.
    public static func script(_ value: HADashboardValue) -> (config: [String: HADashboardValue], deprecated: Bool) {
        var config = value.objectValue ?? [:]
        var deprecated = false
        if let sequence = config["sequence"], !sequence.isNull {
            config["sequence"] = action(sequence.arrayValue == nil ? [sequence] : sequence, deprecated: &deprecated)
        }
        return (config, deprecated)
    }

    /// A trigger, or a list of them.
    public static func trigger(_ value: HADashboardValue, deprecated: inout Bool) -> HADashboardValue {
        if let list = value.arrayValue {
            return .array(list.map { trigger($0, deprecated: &deprecated) })
        }
        guard var object = value.objectValue else {
            return value
        }
        if let nested = object["triggers"], !nested.isNull {
            object["triggers"] = trigger(nested, deprecated: &deprecated)
        }
        if let platform = object.removeValue(forKey: "platform"), object["trigger"] == nil {
            object["trigger"] = platform
        }
        // The behaviours renamed in 2026: the server raises a repair while the old names are used.
        if var options = object["options"]?.objectValue, let behavior = options["behavior"]?.stringValue {
            let renamed = ["any": "each", "last": "all"][behavior]
            if let renamed {
                options["behavior"] = .string(renamed)
                object["options"] = .object(options)
                deprecated = true
            }
        }
        return .object(object)
    }

    /// An action, or a list of them, with the actions it holds.
    public static func action(_ value: HADashboardValue, deprecated: inout Bool) -> HADashboardValue {
        if let list = value.arrayValue {
            return .array(list.map { action($0, deprecated: &deprecated) })
        }
        guard var object = value.objectValue else {
            return value
        }
        if let service = object.removeValue(forKey: "service"), object["action"] == nil {
            object["action"] = service
        }
        // `scene: scene.name`, as scenes were once activated.
        if let scene = object.removeValue(forKey: "scene") {
            object["action"] = "scene.turn_on"
            object["target"] = ["entity_id": scene]
        }
        migratePlayMedia(&object)
        func nested(_ key: String, in object: inout [String: HADashboardValue]) {
            if let value = object[key], !value.isNull {
                object[key] = action(value, deprecated: &deprecated)
            }
        }
        if object["sequence"] != nil {
            object["metadata"] = nil
            nested("sequence", in: &object)
        }
        switch AutomationActionType(.object(object)) {
        case .parallel:
            nested("parallel", in: &object)
        case .choose:
            if let choices = object["choose"]?.arrayValue {
                object["choose"] = .array(choices.map(choice))
            } else if let single = object["choose"], single.objectValue != nil {
                object["choose"] = choice(single)
            }
            nested("default", in: &object)
        case .repeat:
            if var options = object["repeat"]?.objectValue {
                nested("sequence", in: &options)
                object["repeat"] = .object(options)
            }
        case .if:
            nested("then", in: &object)
            nested("else", in: &object)
        case .waitForTrigger:
            if let triggers = object["wait_for_trigger"], !triggers.isNull {
                object["wait_for_trigger"] = trigger(triggers, deprecated: &deprecated)
            }
            nested("on_complete", in: &object)
            nested("on_timeout", in: &object)
        case .waitTemplate:
            nested("on_complete", in: &object)
            nested("on_timeout", in: &object)
        default:
            break
        }
        return .object(object)

        func choice(_ value: HADashboardValue) -> HADashboardValue {
            guard var option = value.objectValue else {
                return value
            }
            nested("sequence", in: &option)
            return .object(option)
        }
    }

    /// `media_player.play_media` with its content beside its data, as it was once written: the
    /// content moves into `data.media`, with the action's `metadata`.
    private static func migratePlayMedia(_ object: inout [String: HADashboardValue]) {
        guard object["action"]?.stringValue == "media_player.play_media", var data = object["data"]?.objectValue,
              data["media_content_id"] != nil || data["media_content_type"] != nil else {
            return
        }
        var media: [String: HADashboardValue] = ["metadata": object["metadata"] ?? .object([:])]
        media["media_content_id"] = data.removeValue(forKey: "media_content_id")
        media["media_content_type"] = data.removeValue(forKey: "media_content_type")
        object["metadata"] = nil
        data["media"] = .object(media)
        object["data"] = .object(data)
    }
}
