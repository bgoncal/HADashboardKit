import Foundation

/// What a request of the system's pages is on the wire, as the frontend sends it: a WebSocket
/// message (its `type` and the fields beside it) or a call of the REST API (its method, path and
/// JSON body), and what the host has to know before sending it: whether it changes anything on the
/// server, and whether what it changes cannot be taken back or can cut the user off (a delete, a
/// restore, a restart, a reset, a change of the network).
public struct SystemPagesServerCall: Equatable, Sendable {
    /// What carries the call.
    public enum Transport: Equatable, Sendable {
        /// A WebSocket message of this `type`.
        case webSocket(type: String)
        /// A call of the REST API: `path` starts with `/api/`.
        case rest(method: SystemPagesRESTMethod, path: String)
    }

    public var transport: Transport
    /// The fields the message is sent with besides its `type`, or the REST call's JSON body.
    public var fields: HADashboardValue
    /// Whether the call creates, changes, deletes, restarts or reloads anything.
    public var changesServer: Bool
    /// Whether what it does cannot be taken back, or can lock the user out: the pages ask first.
    public var isDestructive: Bool
    /// Whether a REST call answers plain text (a log file) rather than JSON; the host hands it
    /// back as a string.
    public var answersText: Bool
    /// The file a REST call sends as a multipart form, instead of its JSON body.
    public var upload: SystemPagesFileUpload?

    public init(
        transport: Transport,
        fields: HADashboardValue = [:],
        changesServer: Bool = false,
        isDestructive: Bool = false,
        answersText: Bool = false,
        upload: SystemPagesFileUpload? = nil
    ) {
        self.transport = transport
        self.fields = fields
        self.changesServer = changesServer
        self.isDestructive = isDestructive
        self.answersText = answersText
        self.upload = upload
    }

    /// What tells one kind of call from another, for a host's allowlist and a preview's canned
    /// answers: the message's type (`backup/info`), the action of a `call_service`
    /// (`call_service homeassistant.restart`), the Supervisor's endpoint of a `supervisor/api`
    /// (`supervisor/api GET /host/info`), or a REST call's method and path without its query
    /// (`GET /api/error_log`).
    public var key: String {
        switch transport {
        case let .webSocket(type):
            if type == Self.callServiceType, let domain = fields["domain"]?.stringValue,
               let service = fields["service"]?.stringValue {
                return "\(type) \(domain).\(service)"
            }
            if type == Self.supervisorType, let endpoint = fields["endpoint"]?.stringValue {
                let method = (fields["method"]?.stringValue ?? "get").uppercased()
                return "\(type) \(method) \(endpoint)"
            }
            return type
        case let .rest(method, path):
            return "\(method.rawValue) \(path.split(separator: "?", maxSplits: 1).first.map(String.init) ?? path)"
        }
    }

    static let callServiceType = "call_service"
    static let supervisorType = "supervisor/api"

    // MARK: The shapes the frontend's calls take

    /// A WebSocket message that only reads.
    public static func read(_ type: String, _ fields: HADashboardValue = [:]) -> SystemPagesServerCall {
        SystemPagesServerCall(transport: .webSocket(type: type), fields: fields)
    }

    /// A WebSocket message that changes something.
    public static func write(
        _ type: String,
        _ fields: HADashboardValue = [:],
        isDestructive: Bool = false
    ) -> SystemPagesServerCall {
        SystemPagesServerCall(
            transport: .webSocket(type: type),
            fields: fields,
            changesServer: true,
            isDestructive: isDestructive
        )
    }

    /// An action performed as the frontend's `hass.callService` does (`call_service`). Every
    /// action changes something.
    public static func service(
        _ domain: String,
        _ service: String,
        data: HADashboardValue? = nil,
        isDestructive: Bool = false
    ) -> SystemPagesServerCall {
        var fields: [String: HADashboardValue] = ["domain": .string(domain), "service": .string(service)]
        if let data {
            fields["service_data"] = data
        }
        return write(callServiceType, .object(fields), isDestructive: isDestructive)
    }

    /// A call of the Supervisor's API through the WebSocket (`supervisor/api`), as the frontend's
    /// `hass.callWS({type: "supervisor/api", endpoint, method, data, timeout})`. A `get` only
    /// reads; anything else changes something.
    public static func supervisor(
        _ endpoint: String,
        method: String = "get",
        data: HADashboardValue? = nil,
        timeout: Int? = nil,
        isDestructive: Bool = false
    ) -> SystemPagesServerCall {
        var fields: [String: HADashboardValue] = ["endpoint": .string(endpoint), "method": .string(method)]
        if let data {
            fields["data"] = data
        }
        if let timeout {
            fields["timeout"] = .number(Double(timeout))
        }
        return SystemPagesServerCall(
            transport: .webSocket(type: supervisorType),
            fields: .object(fields),
            changesServer: method != "get",
            isDestructive: isDestructive
        )
    }

    /// A REST `GET`, answering JSON or, with `answersText`, plain text.
    public static func get(_ path: String, answersText: Bool = false) -> SystemPagesServerCall {
        SystemPagesServerCall(transport: .rest(method: .get, path: path), answersText: answersText)
    }

    /// A REST `POST` with a JSON body. It changes something unless said otherwise (checking the
    /// configuration posts and changes nothing).
    public static func post(
        _ path: String,
        _ body: HADashboardValue = [:],
        changesServer: Bool = true,
        isDestructive: Bool = false
    ) -> SystemPagesServerCall {
        SystemPagesServerCall(
            transport: .rest(method: .post, path: path),
            fields: body,
            changesServer: changesServer,
            isDestructive: isDestructive
        )
    }
}
