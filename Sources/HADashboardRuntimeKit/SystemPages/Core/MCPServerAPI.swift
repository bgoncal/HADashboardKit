import Foundation

/// A way an AI app reaches Home Assistant through the Model Context Protocol server: one of the
/// language model APIs of the server (`LLMApi` of `llm/api/list`).
public struct MCPServerAPI: Identifiable, Equatable, Sendable {
    /// The integration that serves the protocol.
    public static let domain = "mcp_server"
    /// Where the protocol is served for all that was chosen in the integration's options.
    public static let mainPath = "/api/mcp"

    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }

    /// Where the protocol is served for this API alone (`_mcpPath`).
    public var path: String {
        "\(Self.mainPath)/\(id)"
    }

    /// Reads the reply to `llm/api/list`, by name.
    public static func list(from value: HADashboardValue) -> [MCPServerAPI] {
        (value["apis"]?.arrayValue ?? []).compactMap { api in
            guard let id = api["id"]?.stringValue else {
                return nil
            }
            return MCPServerAPI(id: id, name: api["name"]?.stringValue ?? id)
        }
        .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
