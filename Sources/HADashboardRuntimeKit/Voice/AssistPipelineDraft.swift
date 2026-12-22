import Foundation

/// A pipeline as its editor holds it (`AssistPipelineMutableParams`, while some of it may still be
/// missing), with the rules the frontend's dialog and pickers apply as its fields change
/// (`dialog-voice-assistant-pipeline-detail`, `assist-pipeline-detail-*`, `ha-*-picker`).
public struct AssistPipelineDraft: Equatable, Sendable {
    public var name: String
    public var language: String
    public var conversationEngine: String?
    public var conversationLanguage: String?
    /// `nil` until the user says: the server is then sent `true`.
    public var prefersLocalIntents: Bool?
    public var speechToTextEngine: String?
    public var speechToTextLanguage: String?
    public var textToSpeechEngine: String?
    public var textToSpeechLanguage: String?
    public var textToSpeechVoice: String?
    public var wakeWordEntity: String?
    public var wakeWordId: String?

    public init(
        name: String = "",
        language: String = "",
        conversationEngine: String? = nil,
        conversationLanguage: String? = nil,
        prefersLocalIntents: Bool? = nil,
        speechToTextEngine: String? = nil,
        speechToTextLanguage: String? = nil,
        textToSpeechEngine: String? = nil,
        textToSpeechLanguage: String? = nil,
        textToSpeechVoice: String? = nil,
        wakeWordEntity: String? = nil,
        wakeWordId: String? = nil
    ) {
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

    /// A new pipeline as the dialog starts it (`_initData`): in the server's language, or the
    /// user's, cut to its two letters, and with Cloud's speech engines when there is a
    /// subscription to use them with.
    public static func new(
        serverLanguage: String?,
        userLanguage: String,
        cloudSpeechToText: String? = nil,
        cloudTextToSpeech: String? = nil
    ) -> AssistPipelineDraft {
        let language = serverLanguage.flatMap { $0.isEmpty ? nil : $0 } ?? userLanguage
        return AssistPipelineDraft(
            language: String(language.prefix(2)),
            speechToTextEngine: cloudSpeechToText,
            textToSpeechEngine: cloudTextToSpeech
        )
    }

    /// A copy to make another pipeline from, under the name the frontend gives it
    /// (`pipeline.duplicate.name`).
    public func duplicate(named name: String) -> AssistPipelineDraft {
        var copy = self
        copy.name = name
        return copy
    }

    /// Whether the server would take it: the form's required fields have a value.
    public var canBeSaved: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && !language.isEmpty
            && conversationEngine?.isEmpty == false
    }

    /// What the server is sent (`_updatePipeline`): every field, `null` for the ones with no
    /// value, and handling commands locally unless the user said otherwise.
    public var value: HADashboardValue {
        func text(_ value: String?) -> HADashboardValue {
            value.map(HADashboardValue.string) ?? .null
        }
        // A dictionary of its own: the value's literal would leave the nulls out, and the server
        // takes a missing field for an invalid pipeline.
        let fields: [String: HADashboardValue] = [
            "name": .string(name),
            "language": .string(language),
            "conversation_engine": text(conversationEngine),
            "conversation_language": text(conversationLanguage),
            "prefer_local_intents": .bool(prefersLocalIntents ?? true),
            "stt_engine": text(speechToTextEngine),
            "stt_language": text(speechToTextLanguage),
            "tts_engine": text(textToSpeechEngine),
            "tts_language": text(textToSpeechLanguage),
            "tts_voice": text(textToSpeechVoice),
            "wake_word_entity": text(wakeWordEntity),
            "wake_word_id": text(wakeWordId),
        ]
        return .object(fields)
    }

    /// Whether the switch that prefers handling commands locally is shown: not for Home
    /// Assistant's own agent, which is the local one.
    public var offersLocalIntents: Bool {
        conversationEngine != ConversationAgent.homeAssistantId
    }

    /// Whether one of its speech engines is Cloud's by its integration's name, which needs a
    /// subscription (`no_cloud_message`).
    public var usesCloudSpeech: Bool {
        textToSpeechEngine == "cloud" || speechToTextEngine == "cloud"
    }

    // MARK: What the pickers do once their lists are read

    /// Takes the agents that can be chosen (`ha-conversation-agent-picker._updateAgents`): an
    /// agent is picked when none is, Home Assistant's own first when it speaks the language; the
    /// conversation's language follows what the agent takes; an agent that is gone or speaks
    /// nothing is dropped.
    public mutating func apply(agents: [ConversationAgent]) {
        if conversationEngine?.isEmpty != false {
            conversationEngine = ConversationAgent.defaultAgent(among: agents, language: language)?.id
        }
        guard let engine = conversationEngine else {
            return
        }
        let selected = agents.first { $0.id == engine }
        apply(conversationLanguages: selected?.supportedLanguages)
        if selected?.isSelectable != true {
            conversationEngine = nil
        }
    }

    /// Takes the languages the chosen agent understands
    /// (`assist-pipeline-detail-conversation._supportedLanguagesChanged`).
    public mutating func apply(conversationLanguages supported: ConversationLanguages?) {
        switch supported {
        case .all:
            conversationLanguage = "*"
        case let .some(.list(languages)):
            if conversationLanguage.map(languages.contains) != true {
                conversationLanguage = languages.first
            }
        case nil:
            conversationLanguage = nil
        }
    }

    /// Takes the speech-to-text engines that can be chosen (`ha-stt-picker._updateEngines`,
    /// `assist-pipeline-detail-stt._supportedLanguagesChanged`).
    public mutating func apply(speechToTextEngines engines: [SpeechEngine]) {
        guard let engine = speechToTextEngine, !engine.isEmpty else {
            return
        }
        let selected = engines.first { $0.id == engine }
        let languages = selected?.supportedLanguages ?? []
        if speechToTextLanguage.map(languages.contains) != true {
            speechToTextLanguage = languages.first
        }
        if selected?.isSelectable != true {
            speechToTextEngine = nil
        }
    }

    /// Takes the text-to-speech engines that can be chosen (`ha-tts-picker._updateEngines`,
    /// `assist-pipeline-detail-tts._supportedLanguagesChanged`).
    public mutating func apply(textToSpeechEngines engines: [SpeechEngine]) {
        guard let engine = textToSpeechEngine, !engine.isEmpty else {
            return
        }
        let selected = engines.first { $0.id == engine }
        let languages = selected?.supportedLanguages ?? []
        if textToSpeechLanguage.map(languages.contains) != true {
            textToSpeechLanguage = languages.first
        }
        if selected?.isSelectable != true {
            textToSpeechEngine = nil
        }
    }

    /// Takes the voices of the chosen engine in its language (`ha-tts-voice-picker._updateVoices`):
    /// a voice that is not among them gives way to the first one, as a voice is required.
    public mutating func apply(voices: [TextToSpeechVoice]?) {
        if let voice = textToSpeechVoice, voices?.contains(where: { $0.id == voice }) == true {
            return
        }
        textToSpeechVoice = voices?.first?.id
    }

    /// Changes the wake word engine (`assist-pipeline-detail-wakeword.willUpdate`): the wake word
    /// of the engine before it is dropped.
    public mutating func setWakeWordEntity(_ entityId: String?) {
        guard entityId != wakeWordEntity else {
            return
        }
        if wakeWordEntity != nil {
            wakeWordId = nil
        }
        wakeWordEntity = entityId
    }

    /// Takes the wake words the chosen engine knows (`_fetchWakeWords`): the first one, unless the
    /// one chosen is among them.
    public mutating func apply(wakeWords: [WakeWord]) {
        if let id = wakeWordId, wakeWords.contains(where: { $0.id == id }) {
            return
        }
        wakeWordId = wakeWords.first?.id
    }
}
