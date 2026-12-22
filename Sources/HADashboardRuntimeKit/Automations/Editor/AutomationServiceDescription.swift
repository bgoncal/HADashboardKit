import Foundation

/// An action an integration offers, as `get_services` describes it, with what its editor needs:
/// whether it takes a target and of what, whether it answers, and its fields with the selector
/// each is edited by (`ha-service-control`).
public struct AutomationServiceDescription: Identifiable, Equatable, Sendable {
    public let domain: String
    public let service: String
    public var name: String?
    public var description: String?
    /// The target the action takes, as a target selector's options; `nil` when it takes none.
    public let target: HADashboardValue?
    /// Whether the action answers, and whether it has to be asked to (`response.optional`).
    public let returnsResponse: Bool
    public let responseIsOptional: Bool
    /// The fields with a selector, in order of their key, the required ones first. A section's
    /// fields are among them.
    public let fields: [HADashboardFormField]
    /// What each field is called and what it is for, by key.
    public var fieldNames: [String: String]
    public var fieldDescriptions: [String: String]

    /// `light.turn_on`
    public var id: String {
        "\(domain).\(service)"
    }

    public init(domain: String, service: String, value: HADashboardValue) {
        self.domain = domain
        self.service = service
        self.name = value["name"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
        self.description = value["description"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
        self.target = value.objectValue?["target"].map { $0.isNull ? .object([:]) : $0 }
        self.returnsResponse = value["response"] != nil
        self.responseIsOptional = value["response"]?["optional"]?.boolValue ?? false
        var schema: [HADashboardValue] = []
        var names: [String: String] = [:]
        var descriptions: [String: String] = [:]
        func read(_ fields: HADashboardValue?) {
            for (key, field) in (fields?.objectValue ?? [:]).sorted(by: { $0.key < $1.key }) {
                if let nested = field["fields"] {
                    read(nested)
                    continue
                }
                guard let selector = field["selector"] else {
                    continue
                }
                names[key] = field["name"]?.stringValue
                descriptions[key] = field["description"]?.stringValue
                schema.append([
                    "name": .string(key), "selector": selector,
                    "required": .bool(field["required"]?.boolValue ?? false),
                ])
            }
        }
        read(value["fields"])
        let all = HADashboardFormField.fields(.array(schema))
        self.fields = all.filter(\.isRequired) + all.filter { !$0.isRequired }
        self.fieldNames = names
        self.fieldDescriptions = descriptions
    }

    /// Every action of a `get_services` answer, by id.
    public static func actions(in value: HADashboardValue) -> [String: AutomationServiceDescription] {
        var actions: [String: AutomationServiceDescription] = [:]
        for (domain, services) in value.objectValue ?? [:] {
            for (service, description) in services.objectValue ?? [:] {
                actions["\(domain).\(service)"] = AutomationServiceDescription(
                    domain: domain,
                    service: service,
                    value: description
                )
            }
        }
        return actions
    }
}
