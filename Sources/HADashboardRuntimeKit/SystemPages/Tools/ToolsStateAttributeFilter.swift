import Foundation

/// The states tool's attribute filter, as the frontend's `attributeFilterFunc` reads it: a text
/// matches an attribute's name or its value written as JSON, `name:value` a name and its value;
/// case is ignored and `*` matches anything.
public struct ToolsStateAttributeFilter: Sendable {
    private let key: ToolsWildcard
    private let value: ToolsWildcard
    private let hasValue: Bool

    public init(_ filter: String) {
        if let colon = filter.firstIndex(of: ":") {
            self.key = ToolsWildcard(filter[..<colon].trimmingCharacters(in: .whitespaces))
            self.value = ToolsWildcard(filter[filter.index(after: colon)...].trimmingCharacters(in: .whitespaces))
            self.hasValue = true
        } else {
            self.key = ToolsWildcard(filter)
            self.value = key
            self.hasValue = false
        }
    }

    /// Whether any of an entity's attributes matches.
    public func matches(attributes: [String: HADashboardValue]) -> Bool {
        attributes.contains { name, attribute in
            let json = ToolsJSON.string(attribute)
            return hasValue
                ? key.matches(name) && value.matches(json)
                : key.matches(name) || value.matches(json)
        }
    }
}
