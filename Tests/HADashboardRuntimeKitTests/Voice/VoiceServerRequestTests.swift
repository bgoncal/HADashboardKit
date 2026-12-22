import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the voice assistants' and Cloud's pages send the server, command by command and field by
/// field, as the frontend's `src/data/*.ts` send it.
struct VoiceServerRequestTests {
    private let draft = AssistPipelineDraft(
        name: "Local",
        language: "en",
        conversationEngine: "conversation.home_assistant",
        conversationLanguage: "en"
    )

    @Test func pipelinesAreReadAndChanged() {
        #expect(VoiceServerRequest.pipelines.command == "assist_pipeline/pipeline/list")
        #expect(VoiceServerRequest.pipelines.data == [:])
        #expect(VoiceServerRequest.pipeline(id: nil).command == "assist_pipeline/pipeline/get")
        #expect(VoiceServerRequest.pipeline(id: nil).data == [:])
        #expect(VoiceServerRequest.pipeline(id: "a").data == ["pipeline_id": "a"])
        #expect(VoiceServerRequest.createPipeline(draft).command == "assist_pipeline/pipeline/create")
        #expect(VoiceServerRequest.createPipeline(draft).data == draft.value)
        #expect(VoiceServerRequest.updatePipeline(id: "a", draft).command == "assist_pipeline/pipeline/update")
        let update = VoiceServerRequest.updatePipeline(id: "a", draft).data.objectValue
        #expect(update?["pipeline_id"] == "a")
        #expect(update?["name"] == "Local")
        // The fields with no value are sent as null, not left out.
        #expect(update?.keys.contains("stt_engine") == true)
        #expect(update?["stt_engine"] == .null)
        #expect(update?.count == 13)
        #expect(VoiceServerRequest.deletePipeline(id: "a").command == "assist_pipeline/pipeline/delete")
        #expect(VoiceServerRequest.deletePipeline(id: "a").data == ["pipeline_id": "a"])
        #expect(VoiceServerRequest.setPreferredPipeline(id: "a").command == "assist_pipeline/pipeline/set_preferred")
        #expect(VoiceServerRequest.setPreferredPipeline(id: "a").data == ["pipeline_id": "a"])
        #expect(VoiceServerRequest.pipelineLanguages.command == "assist_pipeline/language/list")
        #expect(VoiceServerRequest.assistDevices.command == "assist_pipeline/device/list")
    }

    @Test func pastRunsAreAskedByPipelineAndRun() {
        #expect(VoiceServerRequest.pipelineRuns(pipelineId: "a").command == "assist_pipeline/pipeline_debug/list")
        #expect(VoiceServerRequest.pipelineRuns(pipelineId: "a").data == ["pipeline_id": "a"])
        #expect(VoiceServerRequest.pipelineRun(pipelineId: "a", runId: "r").command == "assist_pipeline/pipeline_debug/get")
        #expect(VoiceServerRequest.pipelineRun(pipelineId: "a", runId: "r").data == [
            "pipeline_id": "a", "pipeline_run_id": "r",
        ])
    }

    @Test func enginesAreAskedForALanguageAndCountryWhenKnown() {
        #expect(VoiceServerRequest.conversationAgents(language: "en", country: "NL").command == "conversation/agent/list")
        #expect(VoiceServerRequest.conversationAgents(language: "en", country: "NL").data == [
            "language": "en", "country": "NL",
        ])
        #expect(VoiceServerRequest.conversationAgents(language: nil, country: nil).data == [:])
        #expect(VoiceServerRequest.languageScores(language: "en", country: nil).command
            == "conversation/agent/homeassistant/language_scores")
        #expect(VoiceServerRequest.speechToTextEngines(language: "en", country: nil).command == "stt/engine/list")
        #expect(VoiceServerRequest.speechToTextEngines(language: "en", country: nil).data == ["language": "en"])
        #expect(VoiceServerRequest.textToSpeechEngines(language: "en", country: nil).command == "tts/engine/list")
        #expect(VoiceServerRequest.textToSpeechEngine(id: "tts.piper").command == "tts/engine/get")
        #expect(VoiceServerRequest.textToSpeechEngine(id: "tts.piper").data == ["engine_id": "tts.piper"])
        #expect(VoiceServerRequest.textToSpeechVoices(engineId: "tts.piper", language: "en_US").command == "tts/engine/voices")
        #expect(VoiceServerRequest.textToSpeechVoices(engineId: "tts.piper", language: "en_US").data == [
            "engine_id": "tts.piper", "language": "en_US",
        ])
        #expect(VoiceServerRequest.wakeWords(entityId: "wake_word.a").command == "wake_word/info")
        #expect(VoiceServerRequest.wakeWords(entityId: "wake_word.a").data == ["entity_id": "wake_word.a"])
        #expect(VoiceServerRequest.wyomingInfo.command == "wyoming/info")
    }

    @Test func aSentenceIsSpokenOverTheRESTAPI() {
        let request = VoiceServerRequest.textToSpeechURL(platform: "tts.piper", message: "Hello", language: "en_US", voice: "amy")
        #expect(request.command == nil)
        #expect(request.method == .post)
        #expect(request.path == "tts_get_url")
        #expect(request.data == [
            "platform": "tts.piper", "message": "Hello", "language": "en_US", "options": ["voice": "amy"],
        ])
        let plain = VoiceServerRequest.textToSpeechURL(platform: "tts.piper", message: "Hello", language: nil, voice: nil)
        #expect(plain.data.objectValue == ["platform": "tts.piper", "message": "Hello", "options": .object([:])])
    }

    @Test func entitiesAreExposedToAssistants() {
        #expect(VoiceServerRequest.exposedEntities.command == "homeassistant/expose_entity/list")
        let expose = VoiceServerRequest.exposeEntities(
            assistants: ["conversation", "cloud.alexa"],
            entityIds: ["light.ceiling"],
            shouldExpose: false
        )
        #expect(expose.command == "homeassistant/expose_entity")
        #expect(expose.data == [
            "assistants": ["conversation", "cloud.alexa"], "entity_ids": ["light.ceiling"], "should_expose": false,
        ])
        #expect(VoiceServerRequest.exposesNewEntities(assistant: "conversation").command
            == "homeassistant/expose_new_entities/get")
        #expect(VoiceServerRequest.exposesNewEntities(assistant: "conversation").data == ["assistant": "conversation"])
        #expect(VoiceServerRequest.setExposesNewEntities(assistant: "conversation", true).command
            == "homeassistant/expose_new_entities/set")
        #expect(VoiceServerRequest.setExposesNewEntities(assistant: "conversation", true).data == [
            "assistant": "conversation", "expose_new": true,
        ])
        #expect(VoiceServerRequest.entityEntries(entityIds: ["light.a"]).command == "config/entity_registry/get_entries")
        #expect(VoiceServerRequest.entityEntries(entityIds: ["light.a"]).data == ["entity_ids": ["light.a"]])
        #expect(VoiceServerRequest.entityEntry(entityId: "light.a").command == "config/entity_registry/get")
        let aliases = VoiceServerRequest.setAliases(entityId: "light.a", aliases: [nil, "Big light"])
        #expect(aliases.command == "config/entity_registry/update")
        #expect(aliases.data.objectValue?["aliases"] == .array([.null, "Big light"]))
    }

    @Test func satellitesAreAskedByEntity() {
        #expect(VoiceServerRequest.satelliteConfiguration(entityId: "assist_satellite.a").command
            == "assist_satellite/get_configuration")
        #expect(VoiceServerRequest.setSatelliteWakeWords(entityId: "assist_satellite.a", wakeWordIds: ["ok_nabu"]).command
            == "assist_satellite/set_wake_words")
        #expect(VoiceServerRequest.setSatelliteWakeWords(entityId: "assist_satellite.a", wakeWordIds: ["ok_nabu"]).data == [
            "entity_id": "assist_satellite.a", "wake_word_ids": ["ok_nabu"],
        ])
        #expect(VoiceServerRequest.testSatelliteConnection(entityId: "assist_satellite.a").command
            == "assist_satellite/test_connection")
    }

    @Test func cloudIsAskedOverTheWebSocket() {
        #expect(VoiceServerRequest.cloudStatus.command == "cloud/status")
        #expect(VoiceServerRequest.cloudSubscription.command == "cloud/subscription")
        #expect(VoiceServerRequest.connectCloudRemote.command == "cloud/remote/connect")
        #expect(VoiceServerRequest.disconnectCloudRemote.command == "cloud/remote/disconnect")
        #expect(VoiceServerRequest.createCloudhook(webhookId: "w").command == "cloud/cloudhook/create")
        #expect(VoiceServerRequest.createCloudhook(webhookId: "w").data == ["webhook_id": "w"])
        #expect(VoiceServerRequest.deleteCloudhook(webhookId: "w").command == "cloud/cloudhook/delete")
        #expect(VoiceServerRequest.removeCloudData.command == "cloud/remove_data")
        #expect(VoiceServerRequest.cloudTextToSpeechInfo.command == "cloud/tts/info")
        #expect(VoiceServerRequest.alexaEntities.command == "cloud/alexa/entities")
        #expect(VoiceServerRequest.alexaEntity(entityId: "light.a").command == "cloud/alexa/entities/get")
        #expect(VoiceServerRequest.syncAlexaEntities.command == "cloud/alexa/sync")
        #expect(VoiceServerRequest.googleEntities.command == "cloud/google_assistant/entities")
        #expect(VoiceServerRequest.googleEntity(entityId: "light.a").command == "cloud/google_assistant/entities/get")
        #expect(VoiceServerRequest.updateGoogleEntity(entityId: "light.a", disablesTwoFactor: true).command
            == "cloud/google_assistant/entities/update")
        #expect(VoiceServerRequest.updateGoogleEntity(entityId: "light.a", disablesTwoFactor: true).data == [
            "entity_id": "light.a", "disable_2fa": true,
        ])
        #expect(VoiceServerRequest.postponeCloudOnboarding.command == "cloud/onboarding/postpone")
        #expect(VoiceServerRequest.completeCloudOnboarding(items: [.remote, .voice]).command == "cloud/onboarding/complete")
        #expect(VoiceServerRequest.completeCloudOnboarding(items: [.remote, .voice]).data == ["items": ["remote", "voice"]])
        #expect(VoiceServerRequest.attemptCloudAutoLogin.command == "cloud/attempt_auto_login_now")
        #expect(VoiceServerRequest.resendCloudAutoLoginConfirmation.command == "cloud/resend_auto_login_confirm")
        #expect(VoiceServerRequest.cancelCloudAutoLogin.command == "cloud/cancel_auto_login")
        #expect(VoiceServerRequest.webhooks.command == "webhook/list")
    }

    @Test func cloudPreferencesSendOnlyWhatChanges() {
        let change = CloudPreferencesChange(isAlexaEnabled: true, googleSecureDevicesPin: "")
        let request = VoiceServerRequest.updateCloudPreferences(change)
        #expect(request.command == "cloud/update_prefs")
        // An emptied PIN is sent as null.
        #expect(request.data.objectValue == ["alexa_enabled": true, "google_secure_devices_pin": .null])
        #expect(VoiceServerRequest.updateCloudPreferences(CloudPreferencesChange(
            textToSpeechDefaultVoice: CloudVoice(language: "en-US", voice: "JennyNeural")
        )).data == ["tts_default_voice": ["en-US", "JennyNeural"]])
    }

    @Test func signingInGoesOverTheRESTAPI() {
        let login = VoiceServerRequest.cloudLogin(email: "a@b.c", password: "secret", checksConnection: nil)
        #expect(login.command == nil)
        #expect(login.method == .post)
        #expect(login.path == "cloud/login")
        #expect(login.data == ["email": "a@b.c", "password": "secret"])
        #expect(login.carriesSecret)
        let code = VoiceServerRequest.cloudLoginCode(email: "a@b.c", code: "123456", checksConnection: false)
        #expect(code.path == "cloud/login")
        #expect(code.data == ["email": "a@b.c", "code": "123456", "check_connection": false])
        #expect(code.carriesSecret)
        #expect(VoiceServerRequest.cloudLogout.path == "cloud/logout")
        #expect(VoiceServerRequest.cloudLogout.method == .post)
        #expect(VoiceServerRequest.cloudForgotPassword(email: "a@b.c").path == "cloud/forgot_password")
        #expect(VoiceServerRequest.cloudForgotPassword(email: "a@b.c").data == ["email": "a@b.c"])
        #expect(VoiceServerRequest.cloudRegister(email: "a@b.c", password: "secret").path == "cloud/register_auto_login")
        #expect(VoiceServerRequest.cloudRegister(email: "a@b.c", password: "secret").data == [
            "email": "a@b.c", "password": "secret",
        ])
        #expect(VoiceServerRequest.cloudRegister(email: "a@b.c", password: "secret").carriesSecret)
        #expect(VoiceServerRequest.syncGoogleEntities.path == "cloud/google_actions/sync")
        #expect(VoiceServerRequest.cloudSupportPackage.path == "cloud/support_package")
        #expect(VoiceServerRequest.cloudSupportPackage.method == .get)
        #expect(!VoiceServerRequest.cloudStatus.carriesSecret)
    }

    @Test func aRequestIsACommandOrARESTCall() {
        #expect(VoiceServerRequest.pipelines.method == nil)
        #expect(VoiceServerRequest.pipelines.path == nil)
        #expect(VoiceServerRequest.cloudLogout.command == nil)
    }

    @Test func readingChangesNothingAndDeletingIsDestructive() {
        for request in [VoiceServerRequest.pipelines, .exposedEntities, .cloudStatus, .pipelineRuns(pipelineId: "a")] {
            #expect(!request.changesServer)
            #expect(!request.isDestructive)
        }
        for request in [
            VoiceServerRequest.createPipeline(draft), .setPreferredPipeline(id: "a"),
            .exposeEntities(assistants: [], entityIds: [], shouldExpose: true), .cloudLogout,
        ] {
            #expect(request.changesServer)
        }
        for request in [
            VoiceServerRequest.deletePipeline(id: "a"), .deleteCloudhook(webhookId: "w"), .removeCloudData, .cloudLogout,
            .disconnectCloudRemote,
        ] {
            #expect(request.isDestructive)
        }
        #expect(!VoiceServerRequest.createPipeline(draft).isDestructive)
    }

    @Test func subscriptionsNameTheirCommand() {
        let options = PipelineRunOptions(text: "turn on the light", pipelineId: "a", conversationId: nil)
        let run = VoiceServerSubscription.runPipeline(options)
        #expect(run.command == "assist_pipeline/run")
        // A conversation that starts is sent as null.
        #expect(run.data.objectValue == [
            "start_stage": "intent", "end_stage": "intent", "input": ["text": "turn on the light"], "pipeline": "a",
            "conversation_id": .null,
        ])
        #expect(run.changesServer)
        #expect(PipelineRunOptions(text: "a", conversationId: "c").data.objectValue?["conversation_id"] == "c")
        #expect(PipelineRunOptions(text: "a").data.objectValue?.keys.contains("pipeline") == false)
        #expect(VoiceServerSubscription.chatLog(conversationId: "c").command == "conversation/chat_log/subscribe")
        #expect(VoiceServerSubscription.chatLog(conversationId: "c").data == ["conversation_id": "c"])
        #expect(VoiceServerSubscription.cloudEvents.command == "cloud/subscribe_events")
        #expect(!VoiceServerSubscription.cloudEvents.changesServer)
        #expect(VoiceServerSubscription.interceptWakeWord(entityId: "assist_satellite.a").command
            == "assist_satellite/intercept_wake_word")
    }
}
