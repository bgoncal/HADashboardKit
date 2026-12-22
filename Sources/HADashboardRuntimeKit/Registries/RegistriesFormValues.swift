import Foundation

/// How the editors read a form's values before sending them, as the frontend's dialogs do.
public enum RegistriesFormValues {
    /// A text trimmed of the spaces around it, empty when there is none.
    public static func text(_ value: HADashboardValue?) -> String {
        (value?.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// A text trimmed, or `null` when nothing is left: `value.trim() || null`.
    public static func textOrNull(_ value: HADashboardValue?) -> HADashboardValue {
        let text = text(value)
        return text.isEmpty ? .null : .string(text)
    }

    /// A list of texts, leaving out the empty ones.
    public static func texts(_ value: HADashboardValue?) -> [String] {
        (value?.arrayValue ?? []).compactMap(\.stringValue)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    /// A list of texts as the server takes it.
    public static func list(_ value: HADashboardValue?) -> HADashboardValue {
        .array(texts(value).map(HADashboardValue.string))
    }

    /// The fields of an entry as the server listed it that a form shows, leaving out what is
    /// `null`: a form reads a missing value as empty.
    public static func picking(_ names: [String], from entry: HADashboardValue?) -> [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [:]
        for name in names {
            if let value = entry?[name], !value.isNull {
                data[name] = value
            }
        }
        return data
    }
}
