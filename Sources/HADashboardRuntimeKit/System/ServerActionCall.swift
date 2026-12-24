import Foundation

/// What the actions tool is about to perform, as its YAML mode writes it: `action`, `target` and
/// `data`, with whatever else was written kept (`tools-action`'s `_serviceData`).
public struct ServerActionCall: Equatable, Sendable {
    public var value: HADashboardValue

    public init(value: HADashboardValue) {
        self.value = value
    }

    /// An action with nothing given to it yet.
    public init(action: String = "") {
        self.value = ["action": .string(action), "target": [:], "data": [:]]
    }

    /// Reads the YAML editor's text; `nil` when it does not read or is not a mapping. Nothing
    /// written is a call without an action.
    public init?(yaml: String) {
        guard let value = AutomationYAML.value(from: yaml), value.isNull || value.objectValue != nil else {
            return nil
        }
        self.value = value.isNull ? [:] : value
    }

    public var yaml: String {
        AutomationYAML.string(from: value)
    }

    /// `light.turn_on`
    public var action: String {
        value["action"]?.stringValue ?? ""
    }

    public var data: HADashboardValue {
        value["data"] ?? [:]
    }

    public var target: HADashboardValue? {
        value["target"]
    }

    /// The action's two parts; `nil` when it is not written as `domain.action`.
    public var parts: (domain: String, service: String)? {
        let parts = action.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 2, !parts[0].isEmpty, !parts[1].isEmpty else {
            return nil
        }
        return (parts[0], parts[1])
    }

    /// Whether something the visual editor cannot show is written: a template anywhere but in the
    /// data and the target, which have a YAML field of their own for it.
    public var needsYAML: Bool {
        (value.objectValue ?? [:]).contains { key, value in
            key != "data" && key != "target" && Self.holdsTemplate(value)
        }
    }

    /// What is missing for it to be performed, in the order the frontend checks.
    ///
    /// - Parameter description: the action as the server describes it, `nil` for one it does not
    ///   know, which is left for the server to refuse.
    public func problem(for description: ServerAction?) -> ServerActionProblem? {
        if action.isEmpty {
            return .noAction
        }
        if parts == nil {
            return .invalidAction
        }
        guard let description, data.stringValue.map(Self.isTemplate) != true else {
            return nil
        }
        if description.acceptsTarget, !hasTarget {
            return .noTarget
        }
        let written = data.objectValue ?? [:]
        return description.fields.first { $0.isRequired && written[$0.key] == nil }.map { .missingField($0.key) }
    }

    /// The data replaced with the examples the server gives of each field.
    public mutating func fillExamples(of description: ServerAction) {
        var data: [String: HADashboardValue] = [:]
        for field in description.fields {
            data[field.key] = field.example.map { AutomationYAML.value(from: $0) ?? .string($0) }
        }
        var fields = value.objectValue ?? [:]
        fields["data"] = .object(data)
        value = .object(fields)
    }

    /// What the action answered, as a template that sets a variable to it.
    public func template(settingTo response: HADashboardValue) -> String {
        let variable = value["response_variable"]?.stringValue ?? "action_response"
        return "{% set \(variable) = \(ToolsJSON.string(response)) %}"
    }

    /// The target may also be written among the data.
    private var hasTarget: Bool {
        value["target"].map { !$0.isNull } == true
            || ["entity_id", "device_id", "area_id"].contains { data.objectValue?[$0] != nil }
    }

    private static func isTemplate(_ text: String) -> Bool {
        ["{%", "{{", "{#"].contains { text.contains($0) }
    }

    private static func holdsTemplate(_ value: HADashboardValue) -> Bool {
        switch value {
        case let .string(text): isTemplate(text)
        case let .array(items): items.contains(where: holdsTemplate)
        case let .object(object): object.values.contains(where: holdsTemplate)
        case .null, .bool, .number: false
        }
    }
}
