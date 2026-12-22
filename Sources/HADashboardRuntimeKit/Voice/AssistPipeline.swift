import Foundation

/// An Assist pipeline in full (`AssistPipeline`): its language, the agent that understands, what
/// hears and what speaks, each with the language it works in.
public struct AssistPipeline: Identifiable, Equatable, Sendable {
    public var id: String
    public var name: String
    public var language: String
    /// An entity id or an integration: `conversation.home_assistant`.
    public var conversationEngine: String
    /// `*` for an agent that takes every language.
    public var conversationLanguage: String?
    public var prefersLocalIntents: Bool
    public var speechToTextEngine: String?
    public var speechToTextLanguage: String?
    public var textToSpeechEngine: String?
    public var textToSpeechLanguage: String?
    public var textToSpeechVoice: String?
    public var wakeWordEntity: String?
    public var wakeWordId: String?

    public init(
        id: String,
        name: String,
        language: String,
        conversationEngine: String,
        conversationLanguage: String? = nil,
        prefersLocalIntents: Bool = false,
        speechToTextEngine: String? = nil,
        speechToTextLanguage: String? = nil,
        textToSpeechEngine: String? = nil,
        textToSpeechLanguage: String? = nil,
        textToSpeechVoice: String? = nil,
        wakeWordEntity: String? = nil,
        wakeWordId: String? = nil
    ) {
        self.id = id
        self.name = name
        self.language = language
        self.conversationEngine = conversationEngine
        self.conversationLanguage = conversationLanguage
        self.prefersLocalIntents = prefersLocalIntents
        self.speechToTextEngine = speechToTextEngine
        self.speechToTextLanguage = speechToTextLanguage
        self.textToSpeechEngine = textToSpeechEngine
        self.textToSpeechLanguage = textToSpeechLanguage
        self.textToSpeechVoice = textToSpeechVoice
        self.wakeWordEntity = wakeWordEntity
        self.wakeWordId = wakeWordId
    }

    /// A pipeline of an `assist_pipeline/pipeline/list` answer; `nil` without an id.
    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            name: value["name"]?.stringValue ?? id,
            language: value["language"]?.stringValue ?? "",
            conversationEngine: value["conversation_engine"]?.stringValue ?? "",
            conversationLanguage: value["conversation_language"]?.stringValue,
            prefersLocalIntents: value["prefer_local_intents"]?.boolValue ?? false,
            speechToTextEngine: value["stt_engine"]?.stringValue,
            speechToTextLanguage: value["stt_language"]?.stringValue,
            textToSpeechEngine: value["tts_engine"]?.stringValue,
            textToSpeechLanguage: value["tts_language"]?.stringValue,
            textToSpeechVoice: value["tts_voice"]?.stringValue,
            wakeWordEntity: value["wake_word_entity"]?.stringValue,
            wakeWordId: value["wake_word_id"]?.stringValue
        )
    }

    /// A conversation entity that hears and speaks itself, which the server lists as a pipeline
    /// (`isConversationEntityPipeline`): it is not stored, its id is the entity's, and its
    /// settings are its integration's.
    public var isConversationEntity: Bool {
        id.hasPrefix("conversation.")
    }

    /// What the pipeline's editor starts from.
    public var draft: AssistPipelineDraft {
        AssistPipelineDraft(
            name: name,
            language: language,
            conversationEngine: conversationEngine.isEmpty ? nil : conversationEngine,
            conversationLanguage: conversationLanguage,
            prefersLocalIntents: prefersLocalIntents,
            speechToTextEngine: speechToTextEngine,
            speechToTextLanguage: speechToTextLanguage,
            textToSpeechEngine: textToSpeechEngine,
            textToSpeechLanguage: textToSpeechLanguage,
            textToSpeechVoice: textToSpeechVoice,
            wakeWordEntity: wakeWordEntity,
            wakeWordId: wakeWordId
        )
    }
}
