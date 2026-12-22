import Foundation

/// Values written as JavaScript's `JSON.stringify` writes them, for what the developer tools
/// match against a value's JSON or copy to the clipboard as JSON.
public enum ToolsJSON {
    /// A value on one line: strings quoted, whole numbers without decimals, a mapping's names in
    /// alphabetical order (the server's order is not kept by ``HADashboardValue``).
    public static func string(_ value: HADashboardValue) -> String {
        switch value {
        case .null:
            return "null"
        case let .bool(bool):
            return bool ? "true" : "false"
        case let .number(number):
            return number == number.rounded() && abs(number) < 1e15 ? String(Int64(number)) : String(number)
        case let .string(string):
            let data = try? JSONSerialization.data(withJSONObject: string, options: [.fragmentsAllowed])
            return data.flatMap { String(data: $0, encoding: .utf8) } ?? "\"\(string)\""
        case let .array(values):
            return "[" + values.map(string).joined(separator: ",") + "]"
        case let .object(object):
            return "{" + object.keys.sorted().map { "\(string(.string($0))):\(string(object[$0] ?? .null))" }
                .joined(separator: ",") + "}"
        }
    }
}
