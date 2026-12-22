import Foundation

/// An app's options as a form: the Supervisor's description of them turned into the fields the
/// frontend's forms are made of, as `supervisor-app-config.ts` does (`_convertSchemaElement`).
public enum AppOptionsSchema {
    /// The kinds of option the form can show (`SUPPORTED_UI_TYPES`): an app with any other kind is
    /// edited as text.
    public static let formTypes: Set<String> = ["string", "select", "boolean", "integer", "float", "schema"]

    /// The names of the options that hold a secret, shown masked (`MASKED_FIELDS`).
    public static let maskedNames: Set<String> = ["password", "secret", "token"]

    /// Whether the options can be shown as a form: the app says what they are made of, and all of
    /// it is of a kind the form shows (`_canShowSchema`).
    public static func canShowForm(_ schema: [HADashboardValue]?) -> Bool {
        guard let schema else {
            return false
        }
        return schema.allSatisfy { ($0["type"]?.stringValue).map(formTypes.contains) ?? false }
    }

    /// The entries the form shows before the unused optional ones are asked for: those that have a
    /// value, and the required ones (`_filteredSchema`).
    public static func used(
        _ schema: [HADashboardValue],
        options: [String: HADashboardValue]
    ) -> [HADashboardValue] {
        schema.filter { entry in
            let hasValue = (entry["name"]?.stringValue).map { options.keys.contains($0) } ?? false
            return hasValue || entry["required"]?.boolValue == true
        }
    }

    /// The form's schema, as the frontend's forms read it (`_convertSchema`).
    public static func form(_ schema: [HADashboardValue]) -> [HADashboardValue] {
        schema.map(field)
    }

    private static func field(_ entry: HADashboardValue) -> HADashboardValue {
        let name = entry["name"] ?? .string("")
        let isRequired = entry["required"] ?? .bool(false)
        // A group of options that is not a list folds away under its name.
        if entry["type"]?.stringValue == "schema", entry["multiple"]?.boolValue != true {
            return .object([
                "name": name, "type": "expandable", "required": isRequired,
                "schema": .array((entry["schema"]?.arrayValue ?? []).map(field)),
            ])
        }
        guard let selector = selector(entry, isForced: false) else {
            return entry
        }
        return .object(["name": name, "required": isRequired, "selector": selector])
    }

    /// The selector an entry is edited with (`_convertSchemaElementToSelector`); `nil` for a kind
    /// with none, unless one is forced, which then is edited as an object.
    static func selector(_ entry: HADashboardValue, isForced: Bool) -> HADashboardValue? {
        let isMultiple = entry["multiple"]?.boolValue == true
        switch entry["type"]?.stringValue {
        case "select":
            return ["select": .object([
                "options": entry["options"] ?? .array([]), "multiple": .bool(isMultiple),
            ])]
        case "string":
            if isMultiple {
                return ["select": ["options": .array([]), "multiple": true, "custom_value": true]]
            }
            let isMasked = (entry["name"]?.stringValue).map(maskedNames.contains) ?? false
            let type = entry["format"]?.stringValue ?? (isMasked ? "password" : "text")
            return ["text": ["type": .string(type)]]
        case "boolean":
            return ["boolean": .object([:])]
        case "schema":
            var fields: [String: HADashboardValue] = [:]
            for child in entry["schema"]?.arrayValue ?? [] {
                guard let name = child["name"]?.stringValue else {
                    continue
                }
                fields[name] = .object([
                    "required": child["required"] ?? .bool(false),
                    "selector": selector(child, isForced: true) ?? ["object": .object([:])],
                ])
            }
            return ["object": .object(["multiple": .bool(isMultiple), "fields": .object(fields)])]
        case "float":
            return ["number": ["mode": "box", "step": "any"]]
        case "integer":
            return ["number": ["mode": "box"]]
        default:
            return isForced ? ["object": .object([:])] : nil
        }
    }

    /// Options written as text, read back: YAML, of which JSON is a part. A `!secret` reference
    /// written bare stays the text it is (`!secret name`), as the frontend's editor keeps it, and
    /// is not taken for the name alone. `nil` when the text is not a mapping.
    public static func options(fromText text: String) -> [String: HADashboardValue]? {
        let pattern = #"(?m)(^|[:\-\[,]\s*)!secret\s+([A-Za-z0-9_\-.]+)\s*(?=$|[,\]}#])"#
        let quoted = text.replacingOccurrences(of: pattern, with: "$1\"!secret $2\"", options: .regularExpression)
        guard let value = try? HADashboardValue(yaml: quoted) else {
            return nil
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? [:] : value.objectValue
    }

    /// Options as the text they are edited as: JSON, which YAML reads, with its keys in order.
    public static func text(of options: [String: HADashboardValue]) -> String {
        let object = HADashboardValue.object(options).anyValue
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(
                  withJSONObject: object,
                  options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
              ) else {
            return "{}"
        }
        return String(decoding: data, as: UTF8.self)
    }
}
