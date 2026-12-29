import Foundation

/// What the pages that run data entry flows ask of the server, as the frontend asks it: a flow's
/// steps over the REST API (`src/data/config_flow.ts`, `options_flow.ts`, `repairs.ts`), and what
/// the "Add integration" list and a flow's words are read from over the WebSocket.
public enum DataEntryFlowServerRequest: Equatable, Sendable {
    /// Starts a flow: `POST /api/<type's path>` with what it is for.
    case create(type: DataEntryFlowType, body: HADashboardValue)
    /// The step a flow is on: `GET /api/<path>/<flow id>`.
    case fetch(type: DataEntryFlowType, flowId: String)
    /// Answers the step a flow is on: `POST /api/<path>/<flow id>` with the form's data, or with the
    /// menu option picked as `next_step_id`.
    case submit(type: DataEntryFlowType, flowId: String, data: HADashboardValue)
    /// Stops a flow before it is done: `DELETE /api/<path>/<flow id>`.
    case delete(type: DataEntryFlowType, flowId: String)
    /// The integrations or helpers that can be set up with a flow:
    /// `GET /api/config/config_entries/flow_handlers?type=<integration|helper>`.
    case flowHandlers(type: ConfigFlowHandlerType)
    /// What every integration is called and how it is set up: `integration/descriptions`.
    case integrationDescriptions
    /// The server's words of a category for some integrations: `frontend/get_translations` with
    /// `category` and `integration`, in the user's language.
    case translations(category: FrontendTranslationCategory, integrations: [String])

    /// The method of a request sent over REST, `nil` for one sent over the WebSocket.
    public var method: DataEntryFlowHTTPMethod? {
        switch self {
        case .create, .submit: .post
        case .fetch, .flowHandlers: .get
        case .delete: .delete
        case .integrationDescriptions, .translations: nil
        }
    }

    /// The path under `/api/` of a request sent over REST, `nil` for one sent over the WebSocket.
    public var path: String? {
        switch self {
        case let .create(type, _):
            type.path
        case let .fetch(type, flowId), let .submit(type, flowId, _), let .delete(type, flowId):
            type.path.map { "\($0)/\(flowId)" }
        case let .flowHandlers(type):
            "config/config_entries/flow_handlers?type=\(type.rawValue)"
        case .integrationDescriptions, .translations:
            nil
        }
    }

    /// What a request is sent with: the body of a REST one, the fields of a WebSocket command.
    public var body: HADashboardValue? {
        switch self {
        case let .create(_, body): body
        case let .submit(_, _, data): data
        case .fetch, .delete, .flowHandlers, .integrationDescriptions: nil
        case let .translations(category, integrations):
            ["category": .string(category.rawValue), "integration": .array(integrations.map(HADashboardValue.string))]
        }
    }

    /// Whether the request changes something on the server, so is not sent again on its own.
    public var changesServer: Bool {
        switch self {
        case .create, .submit, .delete: true
        case .fetch, .flowHandlers, .integrationDescriptions, .translations: false
        }
    }
}
