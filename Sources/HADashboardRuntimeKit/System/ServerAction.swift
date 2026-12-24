import Foundation

/// An action an integration offers, as `get_services` describes it: what it is called, what it
/// does, whether it takes a target and answers, and the fields it takes.
public struct ServerAction: Identifiable, Equatable, Sendable {
    public var domain: String
    public var service: String
    public var name: String?
    public var description: String?
    /// Whether it acts on entities, devices or areas.
    public var acceptsTarget: Bool
    /// Whether it can answer (`response` in its description), so it is performed asking for it.
    public var returnsResponse: Bool
    public var fields: [ServerActionField]

    /// `light.turn_on`
    public var id: String {
        "\(domain).\(service)"
    }

    public init(
        domain: String,
        service: String,
        name: String? = nil,
        description: String? = nil,
        acceptsTarget: Bool = false,
        returnsResponse: Bool = false,
        fields: [ServerActionField] = []
    ) {
        self.domain = domain
        self.service = service
        self.name = name
        self.description = description
        self.acceptsTarget = acceptsTarget
        self.returnsResponse = returnsResponse
        self.fields = fields
    }

    /// Every action of a `get_services` answer, by id.
    public static func actions(in value: HADashboardValue) -> [ServerAction] {
        (value.objectValue ?? [:]).flatMap { domain, services in
            (services.objectValue ?? [:]).map { service, description in
                ServerAction(
                    domain: domain,
                    service: service,
                    name: description["name"]?.stringValue,
                    description: description["description"]?.stringValue,
                    acceptsTarget: description["target"] != nil,
                    returnsResponse: description["response"] != nil,
                    fields: ServerActionField.fields(in: description["fields"])
                )
            }
        }
        .sorted { $0.id < $1.id }
    }
}
