import Foundation

/// What an action is, by the key that says so: the frontend's `ActionType` and `getActionType`
/// (`src/data/script.ts`), which follow the server's `determine_script_action`.
public enum AutomationActionType: String, CaseIterable, Sendable {
    case delay
    case waitTemplate = "wait_template"
    case checkCondition = "check_condition"
    case fireEvent = "fire_event"
    case deviceAction = "device_action"
    case `repeat`
    case choose
    case `if`
    case waitForTrigger = "wait_for_trigger"
    case variables
    case service
    case stop
    case sequence
    case parallel
    case setConversationResponse = "set_conversation_response"
    /// An action this package does not know.
    case unknown

    /// The types the editor offers to add, the action first and the building blocks last.
    public static let offered: [AutomationActionType] = [
        .service, .delay, .waitTemplate, .waitForTrigger, .checkCondition, .fireEvent, .deviceAction, .variables,
        .setConversationResponse, .stop, .choose, .if, .repeat, .sequence, .parallel,
    ]

    /// The type of an action as written.
    public init(_ action: HADashboardValue) {
        if case let .string(text) = action {
            self = text.contains("{{") || text.contains("{%") ? .checkCondition : .unknown
            return
        }
        guard let object = action.objectValue else {
            self = .unknown
            return
        }
        func has(_ key: String) -> Bool {
            object[key] != nil
        }
        if has("delay") {
            self = .delay
        } else if has("wait_template") {
            self = .waitTemplate
        } else if has("condition") || has("and") || has("or") || has("not") {
            self = .checkCondition
        } else if has("event") {
            self = .fireEvent
        } else if has("device_id"), !has("trigger"), !has("condition") {
            self = .deviceAction
        } else if has("repeat") {
            self = .repeat
        } else if has("choose") {
            self = .choose
        } else if has("if") {
            self = .if
        } else if has("wait_for_trigger") {
            self = .waitForTrigger
        } else if has("variables") {
            self = .variables
        } else if has("stop") {
            self = .stop
        } else if has("sequence") {
            self = .sequence
        } else if has("parallel") {
            self = .parallel
        } else if has("set_conversation_response") {
            self = .setConversationResponse
        } else if has("action") || has("service") {
            self = .service
        } else {
            self = .unknown
        }
    }

    /// The key of the strings that name the type: the frontend's `actions.type.<key>`.
    public var stringKey: String {
        switch self {
        case .checkCondition: "condition"
        case .fireEvent: "event"
        case .deviceAction: "device_id"
        default: rawValue
        }
    }
}
