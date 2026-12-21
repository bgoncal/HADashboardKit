import Foundation

/// A field an action takes, as `get_services` describes it.
public struct ServerActionField: Identifiable, Equatable, Sendable {
    public var key: String
    public var name: String?
    public var description: String?
    /// An example of a value, as its text.
    public var example: String?
    public var isRequired: Bool

    public var id: String {
        key
    }

    public init(
        key: String,
        name: String? = nil,
        description: String? = nil,
        example: String? = nil,
        isRequired: Bool = false
    ) {
        self.key = key
        self.name = name
        self.description = description
        self.example = example
        self.isRequired = isRequired
    }

    /// The fields of an action's description, the ones inside sections among them, by key, the
    /// required ones first.
    static func fields(in value: HADashboardValue?) -> [ServerActionField] {
        (value?.objectValue ?? [:]).flatMap { key, field -> [ServerActionField] in
            // A section of fields (`fields.advanced_fields.fields`) holds fields of its own.
            if let nested = field["fields"] {
                return fields(in: nested)
            }
            return [ServerActionField(
                key: key,
                name: field["name"]?.stringValue,
                description: field["description"]?.stringValue,
                example: field["example"]?.stringValue,
                isRequired: field["required"]?.boolValue ?? false
            )]
        }
        .sorted { ($0.isRequired ? 0 : 1, $0.key) < ($1.isRequired ? 0 : 1, $1.key) }
    }
}
