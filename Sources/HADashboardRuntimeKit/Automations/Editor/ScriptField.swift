import Foundation

/// One of the fields a script takes when it is run (`Field` of `src/data/script.ts`): its key, and
/// what is written for it, kept whole.
public struct ScriptField: Identifiable, Equatable, Sendable {
    public var key: String
    /// The field as written: `name`, `description`, `required`, `example`, `default`, `selector`.
    public var fields: [String: HADashboardValue]

    public var id: String {
        key
    }

    public init(key: String, value: HADashboardValue = ["selector": ["text": .null]]) {
        self.key = key
        self.fields = value.objectValue ?? [:]
    }

    public var value: HADashboardValue {
        .object(fields)
    }

    public var name: String? {
        get { fields["name"]?.stringValue }
        set { fields["name"] = newValue.flatMap { $0.isEmpty ? nil : .string($0) } }
    }

    public var description: String? {
        get { fields["description"]?.stringValue }
        set { fields["description"] = newValue.flatMap { $0.isEmpty ? nil : .string($0) } }
    }

    public var isRequired: Bool {
        get { fields["required"]?.boolValue ?? false }
        set { fields["required"] = newValue ? true : nil }
    }

    /// What the field takes, as its selector is written.
    public var selector: HADashboardValue? {
        get { fields["selector"] }
        set { fields["selector"] = newValue }
    }
}
