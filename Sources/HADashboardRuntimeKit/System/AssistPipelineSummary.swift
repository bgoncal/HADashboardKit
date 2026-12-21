import Foundation

/// An Assist pipeline (`AssistPipelineSummary`): what turns speech into text, the agent that understands
/// it, and what speaks the answer.
public struct AssistPipelineSummary: Identifiable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var language: String?
    /// An entity id or an integration: `conversation.home_assistant`, `homeassistant`.
    public var conversationEngine: String?
    public var speechToTextEngine: String?
    public var textToSpeechEngine: String?
    public var textToSpeechVoice: String?
    public var wakeWordEntity: String?

    public init(
        id: String,
        name: String,
        language: String? = nil,
        conversationEngine: String? = nil,
        speechToTextEngine: String? = nil,
        textToSpeechEngine: String? = nil,
        textToSpeechVoice: String? = nil,
        wakeWordEntity: String? = nil
    ) {
        self.id = id
        self.name = name
        self.language = language
        self.conversationEngine = conversationEngine
        self.speechToTextEngine = speechToTextEngine
        self.textToSpeechEngine = textToSpeechEngine
        self.textToSpeechVoice = textToSpeechVoice
        self.wakeWordEntity = wakeWordEntity
    }

    /// A pipeline of an `assist_pipeline/pipeline/list` answer; `nil` without an id.
    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            name: value["name"]?.stringValue ?? id,
            language: value["language"]?.stringValue,
            conversationEngine: value["conversation_engine"]?.stringValue,
            speechToTextEngine: value["stt_engine"]?.stringValue,
            textToSpeechEngine: value["tts_engine"]?.stringValue,
            textToSpeechVoice: value["tts_voice"]?.stringValue,
            wakeWordEntity: value["wake_word_entity"]?.stringValue
        )
    }
}
