import Foundation

/// One message of the server's `render_template` subscription: the template rendered again, or
/// what went wrong with it.
public enum DashboardTemplateResult: Equatable, Sendable {
    /// The text the template rendered to, and what kind of value it is the text of.
    case rendered(String, type: DashboardTemplateResultType = .string)
    case error(DashboardTemplateError)

    /// Reads a message as the server sends it: `{"result": …, "listeners": …}` or
    /// `{"error": …, "level": …}`. `nil` for one that is neither.
    public init?(value: HADashboardValue) {
        if let message = value[Field.error.rawValue]?.stringValue {
            self = .error(DashboardTemplateError(
                message: message,
                level: DashboardTemplateErrorLevel(value: value[Field.level.rawValue]?.stringValue)
            ))
            return
        }
        // A result of `None` arrives without its key, since nulls are left out of a value: the
        // `listeners` beside it still say it is one.
        guard case let .object(object) = value,
              object[Field.result.rawValue] != nil || object[Field.listeners.rawValue] != nil else {
            return nil
        }
        let result = object[Field.result.rawValue] ?? .null
        self = .rendered(Self.text(of: result), type: DashboardTemplateResultType(of: result))
    }

    /// The server parses what a template renders to, so a template that renders a number, a
    /// boolean or a list answers with one, which is shown as its text.
    private static func text(of result: HADashboardValue) -> String {
        switch result {
        case .null:
            return ""
        case let .bool(value):
            return value ? "true" : "false"
        case .number, .string:
            return result.stringValue ?? ""
        case .array, .object:
            guard let data = try? JSONSerialization.data(
                withJSONObject: result.anyValue,
                options: [.sortedKeys, .fragmentsAllowed]
            ) else {
                return ""
            }
            return String(decoding: data, as: UTF8.self)
        }
    }

    /// The fields of a `render_template` message.
    private enum Field: String {
        case result
        case listeners
        case error
        case level
    }
}
