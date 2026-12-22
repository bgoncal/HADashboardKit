import Foundation

/// The preferences of Home Assistant Cloud that a page changes (`updateCloudPref`): only the ones
/// set are sent.
public struct CloudPreferencesChange: Equatable, Sendable {
    public var isGoogleEnabled: Bool?
    public var isAlexaEnabled: Bool?
    public var reportsAlexaState: Bool?
    public var reportsGoogleState: Bool?
    /// The PIN Google asks for before it acts on a secure device; an empty one clears it, as the
    /// frontend sends `null` for it.
    public var googleSecureDevicesPin: String?
    public var textToSpeechDefaultVoice: CloudVoice?
    public var allowsRemoteEnable: Bool?
    public var usesCloudIceServers: Bool?

    public init(
        isGoogleEnabled: Bool? = nil,
        isAlexaEnabled: Bool? = nil,
        reportsAlexaState: Bool? = nil,
        reportsGoogleState: Bool? = nil,
        googleSecureDevicesPin: String? = nil,
        textToSpeechDefaultVoice: CloudVoice? = nil,
        allowsRemoteEnable: Bool? = nil,
        usesCloudIceServers: Bool? = nil
    ) {
        self.isGoogleEnabled = isGoogleEnabled
        self.isAlexaEnabled = isAlexaEnabled
        self.reportsAlexaState = reportsAlexaState
        self.reportsGoogleState = reportsGoogleState
        self.googleSecureDevicesPin = googleSecureDevicesPin
        self.textToSpeechDefaultVoice = textToSpeechDefaultVoice
        self.allowsRemoteEnable = allowsRemoteEnable
        self.usesCloudIceServers = usesCloudIceServers
    }

    /// The fields `cloud/update_prefs` is sent with.
    public var value: HADashboardValue {
        var fields: [String: HADashboardValue] = [:]
        fields["google_enabled"] = isGoogleEnabled.map(HADashboardValue.bool)
        fields["alexa_enabled"] = isAlexaEnabled.map(HADashboardValue.bool)
        fields["alexa_report_state"] = reportsAlexaState.map(HADashboardValue.bool)
        fields["google_report_state"] = reportsGoogleState.map(HADashboardValue.bool)
        fields["google_secure_devices_pin"] = googleSecureDevicesPin.map { $0.isEmpty ? .null : .string($0) }
        fields["tts_default_voice"] = textToSpeechDefaultVoice?.value
        fields["remote_allow_remote_enable"] = allowsRemoteEnable.map(HADashboardValue.bool)
        fields["cloud_ice_servers_enabled"] = usesCloudIceServers.map(HADashboardValue.bool)
        return .object(fields)
    }
}
