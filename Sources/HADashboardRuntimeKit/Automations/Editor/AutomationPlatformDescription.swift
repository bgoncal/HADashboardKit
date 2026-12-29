import Foundation

/// A trigger or a condition an integration offers (`light.turned_on`, `light.is_on`), as the
/// server describes it through `trigger_platforms/subscribe` and `condition_platforms/subscribe`
/// (`TriggerDescription`, `ConditionDescription`): the target it takes, and the fields of its
/// `options`, each with the selector that edits it.
public struct AutomationPlatformDescription: Equatable, Sendable {
    /// `<domain>.<name>`, or the domain alone for an integration's main one.
    public let key: String
    /// The target it takes, as a target selector's options; `nil` when it takes none.
    public let target: HADashboardValue?
    /// The fields of its options, by key. ``HADashboardValue`` does not keep the server's order.
    public let fields: [HADashboardFormField]

    public init(key: String, value: HADashboardValue) {
        self.key = key
        self.target = value.objectValue?["target"].map { $0.isNull ? .object([:]) : $0 }
        let schema = (value["fields"]?.objectValue ?? [:]).sorted { $0.key < $1.key }.compactMap { name, field
            -> HADashboardValue? in
            guard let selector = field["selector"] else {
                return nil
            }
            var entry: [String: HADashboardValue] = [
                "name": .string(name),
                "selector": Self.editable(selector),
                "required": .bool(field["required"]?.boolValue ?? false),
            ]
            entry["default"] = field["default"]
            return .object(entry)
        }
        self.fields = HADashboardFormField.fields(.array(schema))
    }

    /// The descriptions of a subscription's message, by key.
    public static func descriptions(in message: HADashboardValue) -> [String: AutomationPlatformDescription] {
        (message.objectValue ?? [:]).reduce(into: [:]) { descriptions, entry in
            descriptions[entry.key] = AutomationPlatformDescription(key: entry.key, value: entry.value)
        }
    }

    /// The integration the trigger or condition is of (`getTriggerDomain`).
    public var domain: String {
        key.split(separator: ".", maxSplits: 1).first.map(String.init) ?? key
    }

    /// Its name within the integration, `_` for the integration's main one (`getTriggerObjectId`).
    public var name: String {
        let parts = key.split(separator: ".", maxSplits: 1)
        return parts.count == 2 ? String(parts[1]) : "_"
    }

    /// The key of one of its words in the server's translations of a category (`triggers`,
    /// `conditions`): `component.<domain>.<category>.<name>.<path>`.
    public func translationKey(category: FrontendTranslationCategory, _ path: String) -> String {
        "component.\(domain).\(category.rawValue).\(name).\(path)"
    }

    /// What its options start with: each field's default.
    public var defaults: [String: HADashboardValue] {
        HADashboardFormField.initialData(for: fields)
    }

    /// The behaviours a trigger and a condition choose between (`TRIGGER_BEHAVIORS`,
    /// `CONDITION_BEHAVIORS`).
    static func behaviors(mode: String?) -> [String] {
        mode == "condition" ? ["any", "all"] : ["each", "first", "all"]
    }

    /// The selector a field is edited by: the behaviour selector, which only the frontend's
    /// editor draws, is the choice between its behaviours.
    private static func editable(_ selector: HADashboardValue) -> HADashboardValue {
        guard let options = selector.objectValue?["automation_behavior"] else {
            return selector
        }
        let mode = options["mode"]?.stringValue == "condition" ? "condition" : "trigger"
        return [
            "select": [
                "options": .array(behaviors(mode: mode).map(HADashboardValue.string)),
                "mode": "list",
                "translation_key": .string("behavior_\(mode)"),
            ],
        ]
    }
}
