import Foundation

/// A value written as YAML, and read back: what the editors show for what they have no form for,
/// and what their "Edit in YAML" edits. Written in block style, strings quoted whenever YAML would
/// read them as anything else (a time, a number, `on`), keys in the order a configuration is
/// usually written in and then by name: the value's own order is not kept by ``HADashboardValue``.
public enum AutomationYAML {
    /// The keys written first, in this order, in every mapping.
    static let leadingKeys = [
        "id", "alias", "name", "description", "note", "icon", "enabled", "use_blueprint", "path", "input",
        "trigger", "triggers", "condition", "conditions", "action", "actions", "fields", "sequence",
        "if", "then", "else", "choose", "default", "repeat", "entity_id", "device_id", "domain", "type",
        "target", "data",
    ]

    public static func string(from value: HADashboardValue) -> String {
        switch value {
        case .object(let object) where !object.isEmpty:
            lines(object, indent: 0).joined(separator: "\n")
        case .array(let array) where !array.isEmpty:
            lines(array, indent: 0).joined(separator: "\n")
        default:
            scalar(value, indent: 0)
        }
    }

    /// Reads YAML (or JSON, which YAML holds) as Home Assistant does. `nil` for text that is not
    /// YAML; empty text is `null`.
    public static func value(from text: String) -> HADashboardValue? {
        try? HADashboardValue(yaml: text)
    }

    private static func sorted(_ keys: Dictionary<String, HADashboardValue>.Keys) -> [String] {
        keys.sorted { first, second in
            switch (leadingKeys.firstIndex(of: first), leadingKeys.firstIndex(of: second)) {
            case let (first?, second?): first < second
            case (_?, nil): true
            case (nil, _?): false
            case (nil, nil): first < second
            }
        }
    }

    private static func lines(_ object: [String: HADashboardValue], indent: Int) -> [String] {
        let pad = String(repeating: " ", count: indent)
        return sorted(object.keys).flatMap { key -> [String] in
            let value = object[key] ?? .null
            let name = isPlain(key) ? key : quoted(key)
            switch value {
            case .object(let child) where !child.isEmpty:
                return ["\(pad)\(name):"] + lines(child, indent: indent + 2)
            case .array(let child) where !child.isEmpty:
                return ["\(pad)\(name):"] + lines(child, indent: indent + 2)
            default:
                return ["\(pad)\(name): \(scalar(value, indent: indent + 2))"]
            }
        }
    }

    private static func lines(_ array: [HADashboardValue], indent: Int) -> [String] {
        let pad = String(repeating: " ", count: indent)
        return array.flatMap { item -> [String] in
            var nested: [String]
            switch item {
            case .object(let child) where !child.isEmpty:
                nested = lines(child, indent: indent + 2)
            case .array(let child) where !child.isEmpty:
                nested = lines(child, indent: indent + 2)
            default:
                return ["\(pad)- \(scalar(item, indent: indent + 2))"]
            }
            // The first line of what the item holds goes on the dash's line.
            nested[0] = "\(pad)- " + nested[0].dropFirst(indent + 2)
            return nested
        }
    }

    private static func scalar(_ value: HADashboardValue, indent: Int) -> String {
        switch value {
        case .null: "null"
        case let .bool(value): value ? "true" : "false"
        case let .number(value):
            value.rounded() == value && abs(value) < 1e15 ? String(Int(value)) : String(value)
        case let .string(value): string(value, indent: indent)
        case .array: "[]"
        case .object: "{}"
        }
    }

    private static func string(_ value: String, indent: Int) -> String {
        if value.contains("\n"), isBlockSafe(value) {
            let pad = String(repeating: " ", count: indent)
            let endsWithNewline = value.hasSuffix("\n")
            let body = endsWithNewline ? String(value.dropLast()) : value
            let lines = body.components(separatedBy: "\n").map { $0.isEmpty ? "" : pad + $0 }
            return ([endsWithNewline ? "|" : "|-"] + lines).joined(separator: "\n")
        }
        return isPlain(value) ? value : quoted(value)
    }

    /// Whether a text can be written as a literal block: no line that YAML would trim or fold.
    private static func isBlockSafe(_ value: String) -> Bool {
        let body = value.hasSuffix("\n") ? String(value.dropLast()) : value
        guard !body.hasSuffix("\n"), !body.contains("\t"), !body.contains("\r") else {
            return false
        }
        let lines = body.components(separatedBy: "\n")
        return lines.first?.hasPrefix(" ") == false && !lines.contains { $0.hasSuffix(" ") }
    }

    private static let reserved: Set<String> = ["y", "n", "yes", "no", "on", "off", "true", "false", "null", "~"]

    /// Whether YAML reads the text back as the same string when it is written bare.
    private static func isPlain(_ value: String) -> Bool {
        guard let first = value.unicodeScalars.first, let last = value.unicodeScalars.last else {
            return false
        }
        if reserved.contains(value.lowercased()) || CharacterSet.whitespacesAndNewlines.contains(first)
            || CharacterSet.whitespacesAndNewlines.contains(last) {
            return false
        }
        // A digit, a sign or a dot may start a number, a date or a time (`00:05:00`).
        if CharacterSet(charactersIn: "0123456789+-.!&*?[]{}|>@`\"'%,#:=<~").contains(first) {
            return false
        }
        if value.hasSuffix(":") || value.contains(": ") || value.contains(" #") {
            return false
        }
        return !value.unicodeScalars.contains { CharacterSet.controlCharacters.contains($0) }
    }

    private static func quoted(_ value: String) -> String {
        var text = ""
        for scalar in value.unicodeScalars {
            switch scalar {
            case "\\": text += "\\\\"
            case "\"": text += "\\\""
            case "\n": text += "\\n"
            case "\t": text += "\\t"
            case "\r": text += "\\r"
            default:
                if CharacterSet.controlCharacters.contains(scalar) {
                    text += String(format: "\\u%04X", scalar.value)
                } else {
                    text.unicodeScalars.append(scalar)
                }
            }
        }
        return "\"\(text)\""
    }
}
