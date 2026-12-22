import Foundation

/// What the voice assistants' and Cloud's pages follow on the server, as the frontend subscribes
/// to it with `subscribeMessage`: the command, and the fields it is sent with.
public enum VoiceServerSubscription: Equatable, Sendable {
    /// `assist_pipeline/run`: runs a pipeline from text and sends its events as the run goes
    /// (`runAssistPipeline`). The stream ends with the run.
    case runPipeline(PipelineRunOptions)
    /// `conversation/chat_log/subscribe`: what is said in a conversation, as it is said.
    case chatLog(conversationId: String)
    /// `cloud/subscribe_events`: signing in and out of Cloud, as it happens (`CloudEvent`).
    case cloudEvents
    /// `assist_satellite/intercept_wake_word`: the next wake word a satellite hears.
    case interceptWakeWord(entityId: String)

    public var command: String {
        switch self {
        case .runPipeline: "assist_pipeline/run"
        case .chatLog: "conversation/chat_log/subscribe"
        case .cloudEvents: "cloud/subscribe_events"
        case .interceptWakeWord: "assist_satellite/intercept_wake_word"
        }
    }

    /// The fields the command is sent with, besides its type.
    public var data: HADashboardValue {
        switch self {
        case let .runPipeline(options): options.data
        case let .chatLog(conversationId): ["conversation_id": .string(conversationId)]
        case .cloudEvents: [:]
        case let .interceptWakeWord(entityId): ["entity_id": .string(entityId)]
        }
    }

    /// Whether subscribing does something on the server: running a pipeline acts on what it is
    /// told, as saying it to Assist would.
    public var changesServer: Bool {
        switch self {
        case .runPipeline, .interceptWakeWord: true
        case .chatLog, .cloudEvents: false
        }
    }
}
