import Foundation

/// What is switched on in Home Assistant Cloud (`CloudPreferences`).
public struct CloudPreferences: Equatable, Sendable {
    public var isGoogleEnabled: Bool
    public var isAlexaEnabled: Bool
    public var isRemoteEnabled: Bool
    public var allowsRemoteEnable: Bool
    public var googleSecureDevicesPin: String?
    public var cloudhooks: [String: CloudWebhook]
    public var reportsAlexaState: Bool
    public var reportsGoogleState: Bool
    /// The language and the voice Cloud's text-to-speech speaks in.
    public var textToSpeechDefaultVoice: CloudVoice?
    public var usesCloudIceServers: Bool
    public var onboardedItems: [CloudOnboardingItem]
    public var onboardingPostponedUntil: String?

    public init(
        isGoogleEnabled: Bool = false,
        isAlexaEnabled: Bool = false,
        isRemoteEnabled: Bool = false,
        allowsRemoteEnable: Bool = false,
        googleSecureDevicesPin: String? = nil,
        cloudhooks: [String: CloudWebhook] = [:],
        reportsAlexaState: Bool = false,
        reportsGoogleState: Bool = false,
        textToSpeechDefaultVoice: CloudVoice? = nil,
        usesCloudIceServers: Bool = false,
        onboardedItems: [CloudOnboardingItem] = [],
        onboardingPostponedUntil: String? = nil
    ) {
        self.isGoogleEnabled = isGoogleEnabled
        self.isAlexaEnabled = isAlexaEnabled
        self.isRemoteEnabled = isRemoteEnabled
        self.allowsRemoteEnable = allowsRemoteEnable
        self.googleSecureDevicesPin = googleSecureDevicesPin
        self.cloudhooks = cloudhooks
        self.reportsAlexaState = reportsAlexaState
        self.reportsGoogleState = reportsGoogleState
        self.textToSpeechDefaultVoice = textToSpeechDefaultVoice
        self.usesCloudIceServers = usesCloudIceServers
        self.onboardedItems = onboardedItems
        self.onboardingPostponedUntil = onboardingPostponedUntil
    }

    public init(value: HADashboardValue?) {
        let voice = value?["tts_default_voice"]?.arrayValue?.compactMap(\.stringValue) ?? []
        self.init(
            isGoogleEnabled: value?["google_enabled"]?.boolValue ?? false,
            isAlexaEnabled: value?["alexa_enabled"]?.boolValue ?? false,
            isRemoteEnabled: value?["remote_enabled"]?.boolValue ?? false,
            allowsRemoteEnable: value?["remote_allow_remote_enable"]?.boolValue ?? false,
            googleSecureDevicesPin: value?["google_secure_devices_pin"]?.stringValue,
            cloudhooks: (value?["cloudhooks"]?.objectValue ?? [:]).compactMapValues(CloudWebhook.init(value:)),
            reportsAlexaState: value?["alexa_report_state"]?.boolValue ?? false,
            reportsGoogleState: value?["google_report_state"]?.boolValue ?? false,
            textToSpeechDefaultVoice: voice.count == 2 ? CloudVoice(language: voice[0], voice: voice[1]) : nil,
            usesCloudIceServers: value?["cloud_ice_servers_enabled"]?.boolValue ?? false,
            onboardedItems: (value?["onboarded_items"]?.arrayValue ?? []).compactMap(\.stringValue)
                .map { CloudOnboardingItem(rawValue: $0) ?? .unknown },
            onboardingPostponedUntil: value?["onboarding_postponed_until"]?.stringValue
        )
    }
}
