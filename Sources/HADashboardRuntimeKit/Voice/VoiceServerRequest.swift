import Foundation

/// What the voice assistants' and Home Assistant Cloud's pages read from the server or ask it to
/// do, as the frontend does (`src/data/assist_pipeline.ts`, `expose.ts`, `conversation.ts`,
/// `stt.ts`, `tts.ts`, `wake_word.ts`, `assist_satellite.ts`, `cloud.ts`, `alexa.ts`,
/// `google_assistant.ts`, `webhook.ts`, `cloud/tts.ts`, `wyoming.ts`).
///
/// A request is either a WebSocket command (``command`` and its fields in ``data``) or a call to
/// the REST API (``method``, ``path`` under `/api/`, and its body in ``data``).
public enum VoiceServerRequest: Equatable, Sendable {
    // MARK: Assist pipelines

    /// `assist_pipeline/pipeline/list`: the pipelines, and which one is preferred.
    case pipelines
    /// `assist_pipeline/pipeline/get`: one pipeline, the preferred one when `id` is `nil`.
    case pipeline(id: String?)
    /// `assist_pipeline/pipeline/create`.
    case createPipeline(AssistPipelineDraft)
    /// `assist_pipeline/pipeline/update`.
    case updatePipeline(id: String, AssistPipelineDraft)
    /// `assist_pipeline/pipeline/delete`.
    case deletePipeline(id: String)
    /// `assist_pipeline/pipeline/set_preferred`.
    case setPreferredPipeline(id: String)
    /// `assist_pipeline/language/list`: the languages a pipeline can be in.
    case pipelineLanguages
    /// `assist_pipeline/device/list`: the devices that run Assist.
    case assistDevices
    /// `assist_pipeline/pipeline_debug/list`: the runs the server remembers of a pipeline.
    case pipelineRuns(pipelineId: String)
    /// `assist_pipeline/pipeline_debug/get`: the events of one run.
    case pipelineRun(pipelineId: String, runId: String)

    // MARK: Engines

    /// `conversation/agent/list`.
    case conversationAgents(language: String?, country: String?)
    /// `conversation/agent/homeassistant/language_scores`.
    case languageScores(language: String?, country: String?)
    /// `stt/engine/list`.
    case speechToTextEngines(language: String?, country: String?)
    /// `tts/engine/list`.
    case textToSpeechEngines(language: String?, country: String?)
    /// `tts/engine/get`.
    case textToSpeechEngine(id: String)
    /// `tts/engine/voices`.
    case textToSpeechVoices(engineId: String, language: String)
    /// `wake_word/info`: the wake words an engine knows.
    case wakeWords(entityId: String)
    /// `wyoming/info`.
    case wyomingInfo
    /// `POST /api/tts_get_url`: where the audio of a sentence spoken by an engine is served.
    case textToSpeechURL(platform: String, message: String, language: String?, voice: String?)

    // MARK: Exposed entities

    /// `homeassistant/expose_entity/list`.
    case exposedEntities
    /// `homeassistant/expose_entity`: exposes entities to assistants, or stops exposing them.
    case exposeEntities(assistants: [String], entityIds: [String], shouldExpose: Bool)
    /// `homeassistant/expose_new_entities/get`.
    case exposesNewEntities(assistant: String)
    /// `homeassistant/expose_new_entities/set`.
    case setExposesNewEntities(assistant: String, Bool)
    /// `config/entity_registry/get_entries`: entities' entries in full, their aliases among them.
    case entityEntries(entityIds: [String])
    /// `config/entity_registry/get`.
    case entityEntry(entityId: String)
    /// `config/entity_registry/update` with `aliases`; `nil` among them stands for the entity's
    /// own name.
    case setAliases(entityId: String, aliases: [String?])

    // MARK: Satellites

    /// `assist_satellite/get_configuration`.
    case satelliteConfiguration(entityId: String)
    /// `assist_satellite/set_wake_words`.
    case setSatelliteWakeWords(entityId: String, wakeWordIds: [String])
    /// `assist_satellite/test_connection`.
    case testSatelliteConnection(entityId: String)

    // MARK: Home Assistant Cloud, over the WebSocket

    /// `cloud/status`.
    case cloudStatus
    /// `cloud/subscription`.
    case cloudSubscription
    /// `cloud/update_prefs` with the preferences that change.
    case updateCloudPreferences(CloudPreferencesChange)
    /// `cloud/remote/connect`.
    case connectCloudRemote
    /// `cloud/remote/disconnect`.
    case disconnectCloudRemote
    /// `cloud/cloudhook/create`.
    case createCloudhook(webhookId: String)
    /// `cloud/cloudhook/delete`.
    case deleteCloudhook(webhookId: String)
    /// `cloud/remove_data`: deletes what Cloud keeps of this server.
    case removeCloudData
    /// `cloud/tts/info`: the languages and voices of Cloud's text-to-speech.
    case cloudTextToSpeechInfo
    /// `cloud/alexa/entities`.
    case alexaEntities
    /// `cloud/alexa/entities/get`.
    case alexaEntity(entityId: String)
    /// `cloud/alexa/sync`.
    case syncAlexaEntities
    /// `cloud/google_assistant/entities`.
    case googleEntities
    /// `cloud/google_assistant/entities/get`.
    case googleEntity(entityId: String)
    /// `cloud/google_assistant/entities/update`.
    case updateGoogleEntity(entityId: String, disablesTwoFactor: Bool)
    /// `cloud/onboarding/postpone`.
    case postponeCloudOnboarding
    /// `cloud/onboarding/complete`.
    case completeCloudOnboarding(items: [CloudOnboardingItem])
    /// `cloud/attempt_auto_login_now`.
    case attemptCloudAutoLogin
    /// `cloud/resend_auto_login_confirm`.
    case resendCloudAutoLoginConfirmation
    /// `cloud/cancel_auto_login`.
    case cancelCloudAutoLogin
    /// `webhook/list`.
    case webhooks

    // MARK: Home Assistant Cloud, over the REST API

    /// `POST /api/cloud/login` with `email` and `password`, and `check_connection` when said.
    case cloudLogin(email: String, password: String, checksConnection: Bool?)
    /// `POST /api/cloud/login` with `email` and the `code` of a second factor.
    case cloudLoginCode(email: String, code: String, checksConnection: Bool?)
    /// `POST /api/cloud/logout`.
    case cloudLogout
    /// `POST /api/cloud/forgot_password` with `email`.
    case cloudForgotPassword(email: String)
    /// `POST /api/cloud/register_auto_login` with `email` and `password`: makes the account and
    /// signs in once its e-mail address is confirmed.
    case cloudRegister(email: String, password: String)
    /// `POST /api/cloud/google_actions/sync`.
    case syncGoogleEntities
    /// `GET /api/cloud/support_package`: what support asks for, as text.
    case cloudSupportPackage

    /// The WebSocket command, `nil` for a request sent over the REST API.
    public var command: String? {
        switch self {
        case .pipelines: "assist_pipeline/pipeline/list"
        case .pipeline: "assist_pipeline/pipeline/get"
        case .createPipeline: "assist_pipeline/pipeline/create"
        case .updatePipeline: "assist_pipeline/pipeline/update"
        case .deletePipeline: "assist_pipeline/pipeline/delete"
        case .setPreferredPipeline: "assist_pipeline/pipeline/set_preferred"
        case .pipelineLanguages: "assist_pipeline/language/list"
        case .assistDevices: "assist_pipeline/device/list"
        case .pipelineRuns: "assist_pipeline/pipeline_debug/list"
        case .pipelineRun: "assist_pipeline/pipeline_debug/get"
        case .conversationAgents: "conversation/agent/list"
        case .languageScores: "conversation/agent/homeassistant/language_scores"
        case .speechToTextEngines: "stt/engine/list"
        case .textToSpeechEngines: "tts/engine/list"
        case .textToSpeechEngine: "tts/engine/get"
        case .textToSpeechVoices: "tts/engine/voices"
        case .wakeWords: "wake_word/info"
        case .wyomingInfo: "wyoming/info"
        case .exposedEntities: "homeassistant/expose_entity/list"
        case .exposeEntities: "homeassistant/expose_entity"
        case .exposesNewEntities: "homeassistant/expose_new_entities/get"
        case .setExposesNewEntities: "homeassistant/expose_new_entities/set"
        case .entityEntries: "config/entity_registry/get_entries"
        case .entityEntry: "config/entity_registry/get"
        case .setAliases: "config/entity_registry/update"
        case .satelliteConfiguration: "assist_satellite/get_configuration"
        case .setSatelliteWakeWords: "assist_satellite/set_wake_words"
        case .testSatelliteConnection: "assist_satellite/test_connection"
        case .cloudStatus: "cloud/status"
        case .cloudSubscription: "cloud/subscription"
        case .updateCloudPreferences: "cloud/update_prefs"
        case .connectCloudRemote: "cloud/remote/connect"
        case .disconnectCloudRemote: "cloud/remote/disconnect"
        case .createCloudhook: "cloud/cloudhook/create"
        case .deleteCloudhook: "cloud/cloudhook/delete"
        case .removeCloudData: "cloud/remove_data"
        case .cloudTextToSpeechInfo: "cloud/tts/info"
        case .alexaEntities: "cloud/alexa/entities"
        case .alexaEntity: "cloud/alexa/entities/get"
        case .syncAlexaEntities: "cloud/alexa/sync"
        case .googleEntities: "cloud/google_assistant/entities"
        case .googleEntity: "cloud/google_assistant/entities/get"
        case .updateGoogleEntity: "cloud/google_assistant/entities/update"
        case .postponeCloudOnboarding: "cloud/onboarding/postpone"
        case .completeCloudOnboarding: "cloud/onboarding/complete"
        case .attemptCloudAutoLogin: "cloud/attempt_auto_login_now"
        case .resendCloudAutoLoginConfirmation: "cloud/resend_auto_login_confirm"
        case .cancelCloudAutoLogin: "cloud/cancel_auto_login"
        case .webhooks: "webhook/list"
        case .textToSpeechURL, .cloudLogin, .cloudLoginCode, .cloudLogout, .cloudForgotPassword, .cloudRegister,
             .syncGoogleEntities, .cloudSupportPackage:
            nil
        }
    }

    /// The method of a request sent over the REST API, `nil` for a WebSocket command.
    public var method: VoiceHTTPMethod? {
        switch self {
        case .textToSpeechURL, .cloudLogin, .cloudLoginCode, .cloudLogout, .cloudForgotPassword, .cloudRegister,
             .syncGoogleEntities:
            .post
        case .cloudSupportPackage:
            .get
        default:
            nil
        }
    }

    /// The path under `/api/` of a request sent over the REST API, `nil` for a WebSocket command.
    public var path: String? {
        switch self {
        case .textToSpeechURL: "tts_get_url"
        case .cloudLogin, .cloudLoginCode: "cloud/login"
        case .cloudLogout: "cloud/logout"
        case .cloudForgotPassword: "cloud/forgot_password"
        case .cloudRegister: "cloud/register_auto_login"
        case .syncGoogleEntities: "cloud/google_actions/sync"
        case .cloudSupportPackage: "cloud/support_package"
        default: nil
        }
    }

    /// What the request is sent with: the fields of a WebSocket command besides its type, or the
    /// body of a REST call (an empty object for one sent with none). A `null` among them is sent
    /// as `null`, not left out.
    public var data: HADashboardValue {
        switch self {
        case .pipelines, .pipelineLanguages, .assistDevices, .wyomingInfo, .exposedEntities, .cloudStatus,
             .cloudSubscription, .connectCloudRemote, .disconnectCloudRemote, .removeCloudData,
             .cloudTextToSpeechInfo, .alexaEntities, .syncAlexaEntities, .googleEntities, .postponeCloudOnboarding,
             .attemptCloudAutoLogin, .resendCloudAutoLoginConfirmation, .cancelCloudAutoLogin, .webhooks,
             .cloudLogout, .syncGoogleEntities, .cloudSupportPackage:
            return [:]
        case let .pipeline(id):
            return Self.object(["pipeline_id": id.map(HADashboardValue.string)])
        case let .createPipeline(draft):
            return draft.value
        case let .updatePipeline(id, draft):
            return .object((draft.value.objectValue ?? [:]).merging(["pipeline_id": .string(id)]) { $1 })
        case let .deletePipeline(id), let .setPreferredPipeline(id):
            return ["pipeline_id": .string(id)]
        case let .pipelineRuns(pipelineId):
            return ["pipeline_id": .string(pipelineId)]
        case let .pipelineRun(pipelineId, runId):
            return ["pipeline_id": .string(pipelineId), "pipeline_run_id": .string(runId)]
        case let .conversationAgents(language, country), let .languageScores(language, country),
             let .speechToTextEngines(language, country), let .textToSpeechEngines(language, country):
            return Self.object([
                "language": language.map(HADashboardValue.string),
                "country": country.map(HADashboardValue.string),
            ])
        case let .textToSpeechEngine(id):
            return ["engine_id": .string(id)]
        case let .textToSpeechVoices(engineId, language):
            return ["engine_id": .string(engineId), "language": .string(language)]
        case let .wakeWords(entityId), let .entityEntry(entityId), let .satelliteConfiguration(entityId),
             let .testSatelliteConnection(entityId), let .alexaEntity(entityId), let .googleEntity(entityId):
            return ["entity_id": .string(entityId)]
        case let .textToSpeechURL(platform, message, language, voice):
            return Self.object([
                "platform": .string(platform),
                "message": .string(message),
                "language": language.map(HADashboardValue.string),
                "options": .object(Self.object(["voice": voice.map(HADashboardValue.string)]).objectValue ?? [:]),
            ])
        case let .exposeEntities(assistants, entityIds, shouldExpose):
            return [
                "assistants": .array(assistants.map(HADashboardValue.string)),
                "entity_ids": .array(entityIds.map(HADashboardValue.string)),
                "should_expose": .bool(shouldExpose),
            ]
        case let .exposesNewEntities(assistant):
            return ["assistant": .string(assistant)]
        case let .setExposesNewEntities(assistant, exposesNew):
            return ["assistant": .string(assistant), "expose_new": .bool(exposesNew)]
        case let .entityEntries(entityIds):
            return ["entity_ids": .array(entityIds.map(HADashboardValue.string))]
        case let .setAliases(entityId, aliases):
            return [
                "entity_id": .string(entityId),
                "aliases": .array(aliases.map { $0.map(HADashboardValue.string) ?? .null }),
            ]
        case let .setSatelliteWakeWords(entityId, wakeWordIds):
            return [
                "entity_id": .string(entityId),
                "wake_word_ids": .array(wakeWordIds.map(HADashboardValue.string)),
            ]
        case let .updateCloudPreferences(change):
            return change.value
        case let .createCloudhook(webhookId), let .deleteCloudhook(webhookId):
            return ["webhook_id": .string(webhookId)]
        case let .updateGoogleEntity(entityId, disablesTwoFactor):
            return ["entity_id": .string(entityId), "disable_2fa": .bool(disablesTwoFactor)]
        case let .completeCloudOnboarding(items):
            return ["items": .array(items.map { .string($0.rawValue) })]
        case let .cloudLogin(email, password, checksConnection):
            return Self.object([
                "email": .string(email),
                "password": .string(password),
                "check_connection": checksConnection.map(HADashboardValue.bool),
            ])
        case let .cloudLoginCode(email, code, checksConnection):
            return Self.object([
                "email": .string(email),
                "code": .string(code),
                "check_connection": checksConnection.map(HADashboardValue.bool),
            ])
        case let .cloudForgotPassword(email):
            return ["email": .string(email)]
        case let .cloudRegister(email, password):
            return ["email": .string(email), "password": .string(password)]
        }
    }

    /// Whether the request changes something on the server, so is not sent again on its own.
    public var changesServer: Bool {
        switch self {
        case .pipelines, .pipeline, .pipelineLanguages, .assistDevices, .pipelineRuns, .pipelineRun,
             .conversationAgents, .languageScores, .speechToTextEngines, .textToSpeechEngines, .textToSpeechEngine,
             .textToSpeechVoices, .wakeWords, .wyomingInfo, .exposedEntities, .exposesNewEntities, .entityEntries,
             .entityEntry, .satelliteConfiguration, .cloudStatus, .cloudSubscription, .cloudTextToSpeechInfo,
             .alexaEntities, .alexaEntity, .googleEntities, .googleEntity, .webhooks, .cloudSupportPackage:
            false
        // Speaking a sentence makes an audio file the server keeps for a while; nothing of its
        // settings changes, but it is not asked again on its own either.
        case .textToSpeechURL, .testSatelliteConnection:
            true
        case .createPipeline, .updatePipeline, .deletePipeline, .setPreferredPipeline, .exposeEntities,
             .setExposesNewEntities, .setAliases, .setSatelliteWakeWords, .updateCloudPreferences,
             .connectCloudRemote, .disconnectCloudRemote, .createCloudhook, .deleteCloudhook, .removeCloudData,
             .syncAlexaEntities, .updateGoogleEntity, .postponeCloudOnboarding, .completeCloudOnboarding,
             .attemptCloudAutoLogin, .resendCloudAutoLoginConfirmation, .cancelCloudAutoLogin, .cloudLogin,
             .cloudLoginCode, .cloudLogout, .cloudForgotPassword, .cloudRegister, .syncGoogleEntities:
            true
        }
    }

    /// Whether the request deletes something, or can cut what reaches the server: the pages ask
    /// before sending it where the frontend does.
    public var isDestructive: Bool {
        switch self {
        case .deletePipeline, .deleteCloudhook, .removeCloudData, .cloudLogout, .disconnectCloudRemote:
            true
        default:
            false
        }
    }

    /// Whether what the request is sent with holds a password or a sign-in code, which is never
    /// written to a log.
    public var carriesSecret: Bool {
        switch self {
        case .cloudLogin, .cloudLoginCode, .cloudRegister: true
        default: false
        }
    }

    /// An object of the fields that have a value: what the frontend leaves `undefined` is not sent.
    private static func object(_ fields: [String: HADashboardValue?]) -> HADashboardValue {
        .object(fields.compactMapValues { $0 })
    }
}
