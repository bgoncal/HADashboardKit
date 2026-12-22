import Foundation

/// How a request of the Apps pages reaches the server.
public enum AppsServerMessage: Equatable, Sendable {
    /// The WebSocket command `supervisor/api`, with the `endpoint`, `method`, `data` and `timeout`
    /// the frontend sends.
    case supervisor(
        endpoint: String,
        method: AppsSupervisorMethod,
        data: HADashboardValue?,
        timeout: AppsRequestTimeout
    )
    /// `GET /api/<path>`, answered with text (`callApi("GET", path)`).
    case rest(path: String)

    /// The command every Supervisor request is.
    public static let supervisorCommand = "supervisor/api"

    /// The whole WebSocket message, as the frontend writes it: `data` only when there is any, and
    /// `timeout` only as `null`. `nil` for a call to the REST API.
    public var webSocketMessage: HADashboardValue? {
        guard case let .supervisor(endpoint, method, data, timeout) = self else {
            return nil
        }
        var message: [String: HADashboardValue] = [
            "type": .string(Self.supervisorCommand),
            "endpoint": .string(endpoint),
            "method": .string(method.rawValue),
        ]
        if let data {
            message["data"] = data
        }
        if timeout == .unlimited {
            message["timeout"] = .null
        }
        return .object(message)
    }

    /// The address of a call to the REST API, from the server's root. `nil` for a command.
    public var restAddress: String? {
        if case let .rest(path) = self {
            return "/api/\(path)"
        }
        return nil
    }
}
