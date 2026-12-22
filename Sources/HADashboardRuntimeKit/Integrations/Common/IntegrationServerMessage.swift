import Foundation

/// What a request of an integration's panel is on the wire, as the frontend sends it: a WebSocket
/// command with its fields, an action (`call_service`), or a call to the server's REST API.
public enum IntegrationServerMessage: Equatable, Sendable {
    /// A WebSocket command: its `type`, and the fields sent with it besides the type.
    case command(type: String, data: HADashboardValue)
    /// An action performed over the WebSocket (`call_service`), with its data and target, and
    /// whether what it answers is asked for (`return_response`).
    case action(
        domain: String,
        service: String,
        data: HADashboardValue,
        target: HADashboardValue?,
        returnsResponse: Bool
    )
    /// A call to the REST API: the path starts with `/api/`.
    case rest(method: IntegrationRESTMethod, path: String, body: HADashboardValue?)

    /// The command's type, for a WebSocket command.
    public var commandType: String? {
        if case let .command(type, _) = self {
            return type
        }
        return nil
    }

    /// The fields a command, an action or a REST call is sent with.
    public var data: HADashboardValue {
        switch self {
        case let .command(_, data), let .action(_, _, data, _, _):
            data
        case let .rest(_, _, body):
            body ?? [:]
        }
    }

    /// The whole WebSocket message, as the frontend's `callWS` or `subscribeMessage` is given it
    /// (the id is the connection's to add): the fields with the `type` among them. `nil` for a
    /// REST call.
    public var webSocketMessage: HADashboardValue? {
        switch self {
        case let .command(type, data):
            return data.merging(["type": .string(type)])
        case let .action(domain, service, data, target, returnsResponse):
            var message: [String: HADashboardValue] = [
                "type": "call_service",
                "domain": .string(domain),
                "service": .string(service),
                "service_data": data,
                "return_response": .bool(returnsResponse),
            ]
            if let target {
                message["target"] = target
            }
            return .object(message)
        case .rest:
            return nil
        }
    }
}
