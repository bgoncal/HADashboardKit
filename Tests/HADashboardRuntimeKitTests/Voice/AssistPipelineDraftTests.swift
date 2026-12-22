import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// A pipeline as its editor holds it, and what the frontend's pickers do to it as their lists come.
struct AssistPipelineDraftTests {
    private let agents = [
        ConversationAgent(id: "conversation.chatgpt", name: "ChatGPT", supportedLanguages: .all),
        ConversationAgent(id: "conversation.home_assistant", name: "Home Assistant", supportedLanguages: .list(["en", "nl"])),
        ConversationAgent(id: "conversation.mute", name: "Mute", supportedLanguages: .list([])),
    ]

    @Test func aPipelineIsReadInFullFromTheDemoServersAnswer() {
        let pipelines = VoiceAssistPipelines(value: .object([
            "pipelines": [.object([
                "conversation_engine": "conversation.home_assistant", "conversation_language": "en", "language": "en",
                "name": "Home Assistant", "stt_engine": .null, "stt_language": .null, "tts_engine": .null,
                "tts_language": .null, "tts_voice": .null, "wake_word_entity": .null, "wake_word_id": .null,
                "prefer_local_intents": false, "id": "01maacr7evm66cxwqsh21j2kh8",
            ])],
            "preferred_pipeline": "01maacr7evm66cxwqsh21j2kh8",
        ]))
        #expect(pipelines.preferredId == "01maacr7evm66cxwqsh21j2kh8")
        #expect(pipelines.pipelines == [AssistPipeline(
            id: "01maacr7evm66cxwqsh21j2kh8",
            name: "Home Assistant",
            language: "en",
            conversationEngine: "conversation.home_assistant",
            conversationLanguage: "en"
        )])
        #expect(!pipelines.canDelete("01maacr7evm66cxwqsh21j2kh8"))
        #expect(pipelines.canDelete("other"))
        #expect(pipelines.pipelines.first?.isConversationEntity == false)
        #expect(AssistPipeline(id: "conversation.chatgpt", name: "", language: "", conversationEngine: "").isConversationEntity)
    }

    @Test func everyFieldIsSentAndTheEmptyOnesAsNull() {
        let draft = AssistPipelineDraft(name: "Local", language: "en", conversationEngine: "conversation.home_assistant")
        #expect(draft.value.objectValue == [
            "name": "Local", "language": "en", "conversation_engine": "conversation.home_assistant",
            "conversation_language": .null, "prefer_local_intents": true, "stt_engine": .null, "stt_language": .null,
            "tts_engine": .null, "tts_language": .null, "tts_voice": .null, "wake_word_entity": .null,
            "wake_word_id": .null,
        ])
        var chosen = draft
        chosen.prefersLocalIntents = false
        #expect(chosen.value.objectValue?["prefer_local_intents"] == false)
    }

    @Test func aNewPipelineStartsInTheServersLanguageWithCloudsEngines() {
        let draft = AssistPipelineDraft.new(
            serverLanguage: "en-GB",
            userLanguage: "nl",
            cloudSpeechToText: "stt.home_assistant_cloud",
            cloudTextToSpeech: "tts.home_assistant_cloud"
        )
        #expect(draft.language == "en")
        #expect(draft.speechToTextEngine == "stt.home_assistant_cloud")
        #expect(draft.textToSpeechEngine == "tts.home_assistant_cloud")
        #expect(AssistPipelineDraft.new(serverLanguage: nil, userLanguage: "nl").language == "nl")
        #expect(!draft.canBeSaved)
    }

    @Test func aCopyKeepsEverythingButTheName() {
        let pipeline = AssistPipeline(
            id: "a",
            name: "Local",
            language: "en",
            conversationEngine: "conversation.home_assistant",
            speechToTextEngine: "stt.whisper"
        )
        let copy = pipeline.draft.duplicate(named: "Local (Copy)")
        #expect(copy.name == "Local (Copy)")
        #expect(copy.speechToTextEngine == "stt.whisper")
        #expect(copy.canBeSaved)
    }

    @Test func theAgentIsChosenAndItsLanguageFollows() {
        var draft = AssistPipelineDraft(language: "nl")
        draft.apply(agents: agents)
        // Home Assistant's own agent first when it speaks the language.
        #expect(draft.conversationEngine == "conversation.home_assistant")
        #expect(draft.conversationLanguage == "en")
        #expect(!draft.offersLocalIntents)

        var german = AssistPipelineDraft(language: "de")
        german.apply(agents: agents)
        #expect(german.conversationEngine == "conversation.chatgpt")
        #expect(german.conversationLanguage == "*")
        #expect(german.offersLocalIntents)

        var kept = AssistPipelineDraft(language: "nl", conversationEngine: "conversation.home_assistant", conversationLanguage: "nl")
        kept.apply(agents: agents)
        #expect(kept.conversationLanguage == "nl")

        var gone = AssistPipelineDraft(language: "nl", conversationEngine: "conversation.mute", conversationLanguage: "nl")
        gone.apply(agents: agents)
        #expect(gone.conversationEngine == nil)
        #expect(gone.conversationLanguage == nil)
    }

    @Test func aSpeechEnginesLanguageFollowsWhatItSupports() {
        let engines = [
            SpeechEngine(id: "stt.whisper", supportedLanguages: ["en", "nl"]),
            SpeechEngine(id: "stt.other", supportedLanguages: []),
        ]
        var draft = AssistPipelineDraft(speechToTextEngine: "stt.whisper", speechToTextLanguage: "de")
        draft.apply(speechToTextEngines: engines)
        #expect(draft.speechToTextLanguage == "en")
        draft.speechToTextLanguage = "nl"
        draft.apply(speechToTextEngines: engines)
        #expect(draft.speechToTextLanguage == "nl")
        draft.speechToTextEngine = "stt.other"
        draft.apply(speechToTextEngines: engines)
        #expect(draft.speechToTextEngine == nil)

        var speech = AssistPipelineDraft(textToSpeechEngine: "tts.piper")
        speech.apply(textToSpeechEngines: [SpeechEngine(id: "tts.piper", supportedLanguages: ["en_US"])])
        #expect(speech.textToSpeechLanguage == "en_US")
        speech.apply(voices: [TextToSpeechVoice(id: "amy", name: "Amy"), TextToSpeechVoice(id: "ryan", name: "Ryan")])
        #expect(speech.textToSpeechVoice == "amy")
        speech.textToSpeechVoice = "ryan"
        speech.apply(voices: [TextToSpeechVoice(id: "amy", name: "Amy"), TextToSpeechVoice(id: "ryan", name: "Ryan")])
        #expect(speech.textToSpeechVoice == "ryan")
        speech.apply(voices: nil)
        #expect(speech.textToSpeechVoice == nil)
    }

    @Test func deprecatedEnginesAreOfferedOnlyWhileChosen() {
        let engines = [SpeechEngine(id: "tts.old", isDeprecated: true), SpeechEngine(id: "tts.new")]
        #expect(SpeechEngine.offered(engines, selected: nil).map(\.id) == ["tts.new"])
        #expect(SpeechEngine.offered(engines, selected: "tts.old").map(\.id) == ["tts.old", "tts.new"])
        #expect(SpeechEngine(id: "tts.new").isEntity)
        #expect(!SpeechEngine(id: "cloud").isEntity)
    }

    @Test func theWakeWordFollowsItsEngine() {
        var draft = AssistPipelineDraft(wakeWordEntity: "wake_word.a", wakeWordId: "ok_nabu")
        draft.setWakeWordEntity("wake_word.b")
        #expect(draft.wakeWordId == nil)
        draft.apply(wakeWords: [WakeWord(id: "hey_jarvis", name: "Hey Jarvis")])
        #expect(draft.wakeWordId == "hey_jarvis")
        draft.apply(wakeWords: [WakeWord(id: "alexa", name: "Alexa"), WakeWord(id: "hey_jarvis", name: "Hey Jarvis")])
        #expect(draft.wakeWordId == "hey_jarvis")
    }

    @Test func theEnginesAreReadFromTheDemoServersAnswers() {
        #expect(ConversationAgent.list(from: ["agents": [
            ["id": "conversation.home_assistant", "name": "Home Assistant", "supported_languages": ["en"]],
            ["id": "conversation.any", "name": "Any", "supported_languages": "*"],
        ]]) == [
            ConversationAgent(id: "conversation.home_assistant", name: "Home Assistant", supportedLanguages: .list(["en"])),
            ConversationAgent(id: "conversation.any", name: "Any", supportedLanguages: .all),
        ])
        #expect(SpeechEngine.list(from: ["providers": [["engine_id": "stt.demo_stt", "supported_languages": ["en"]]]])
            == [SpeechEngine(id: "stt.demo_stt", supportedLanguages: ["en"])])
        #expect(TextToSpeechVoice.list(from: ["voices": [["voice_id": "amy", "name": "Amy"]]])
            == [TextToSpeechVoice(id: "amy", name: "Amy")])
        #expect(TextToSpeechVoice.list(from: .object(["voices": .null])) == nil)
        #expect(WakeWord.list(from: ["wake_words": [["id": "ok_nabu", "name": "Okay Nabu", "phrase": "okay nabu"]]])
            == [WakeWord(id: "ok_nabu", name: "Okay Nabu", phrase: "okay nabu")])
        #expect(AssistDevice.list(from: [["device_id": "d", "pipeline_entity": "select.a"]])
            == [AssistDevice(deviceId: "d", pipelineEntity: "select.a")])
    }

    @Test func aDeviceUsesThePreferredPipelineOrTheOneItNames() {
        let pipelines = VoiceAssistPipelines(
            pipelines: [AssistPipeline(id: "a", name: "Home Assistant", language: "en", conversationEngine: "c")],
            preferredId: "a"
        )
        let device = AssistDevice(deviceId: "d", pipelineEntity: "select.a")
        #expect(device.pipeline(selected: "preferred", in: pipelines) == ("Home Assistant", true))
        #expect(device.pipeline(selected: "Local", in: pipelines) == ("Local", false))
        #expect(device.pipeline(selected: nil, in: pipelines) == (nil, false))
    }
}
