import Foundation

/// How the server stands with Home Assistant Cloud (`CloudStatus`, `cloud/status`): whether
/// someone is signed in, and then the account's state and preferences.
public struct CloudStatus: Equatable, Sendable {
    public var isLoggedIn: Bool
    public var connection: CloudConnectionState
    public var usesSSL: Bool
    /// The account that waits for its e-mail address to be confirmed to sign in, when not signed in.
    public var autoLogin: CloudAutoLogin?
    // The rest is of someone signed in.
    public var email: String?
    public var lastDisconnectReason: String?
    public var isGoogleRegistered: Bool
    public var isGoogleLocallyConnected: Bool
    public var googleEntities: EntityDomainFilter
    public var isAlexaRegistered: Bool
    public var alexaEntities: EntityDomainFilter
    public var preferences: CloudPreferences
    public var remoteDomain: String?
    public var isRemoteConnected: Bool
    public var remoteCertificate: CloudCertificate?
    public var remoteCertificateStatus: CloudCertificateStatus?
    public var hasActiveSubscription: Bool
    public var isOnboardingPostponed: Bool
    public var isOnboardingCompleted: Bool

    public init(
        isLoggedIn: Bool = false,
        connection: CloudConnectionState = .disconnected,
        usesSSL: Bool = false,
        autoLogin: CloudAutoLogin? = nil,
        email: String? = nil,
        lastDisconnectReason: String? = nil,
        isGoogleRegistered: Bool = false,
        isGoogleLocallyConnected: Bool = false,
        googleEntities: EntityDomainFilter = EntityDomainFilter(),
        isAlexaRegistered: Bool = false,
        alexaEntities: EntityDomainFilter = EntityDomainFilter(),
        preferences: CloudPreferences = CloudPreferences(),
        remoteDomain: String? = nil,
        isRemoteConnected: Bool = false,
        remoteCertificate: CloudCertificate? = nil,
        remoteCertificateStatus: CloudCertificateStatus? = nil,
        hasActiveSubscription: Bool = false,
        isOnboardingPostponed: Bool = false,
        isOnboardingCompleted: Bool = false
    ) {
        self.isLoggedIn = isLoggedIn
        self.connection = connection
        self.usesSSL = usesSSL
        self.autoLogin = autoLogin
        self.email = email
        self.lastDisconnectReason = lastDisconnectReason
        self.isGoogleRegistered = isGoogleRegistered
        self.isGoogleLocallyConnected = isGoogleLocallyConnected
        self.googleEntities = googleEntities
        self.isAlexaRegistered = isAlexaRegistered
        self.alexaEntities = alexaEntities
        self.preferences = preferences
        self.remoteDomain = remoteDomain
        self.isRemoteConnected = isRemoteConnected
        self.remoteCertificate = remoteCertificate
        self.remoteCertificateStatus = remoteCertificateStatus
        self.hasActiveSubscription = hasActiveSubscription
        self.isOnboardingPostponed = isOnboardingPostponed
        self.isOnboardingCompleted = isOnboardingCompleted
    }

    public init(value: HADashboardValue) {
        self.init(
            isLoggedIn: value["logged_in"]?.boolValue ?? false,
            connection: value["cloud"]?.stringValue.map { CloudConnectionState(rawValue: $0) ?? .unknown }
                ?? .disconnected,
            usesSSL: value["http_use_ssl"]?.boolValue ?? false,
            autoLogin: value["auto_login"].flatMap(CloudAutoLogin.init(value:)),
            email: value["email"]?.stringValue,
            lastDisconnectReason: value["cloud_last_disconnect_reason"]?["reason"]?.stringValue,
            isGoogleRegistered: value["google_registered"]?.boolValue ?? false,
            isGoogleLocallyConnected: value["google_local_connected"]?.boolValue ?? false,
            googleEntities: EntityDomainFilter(value: value["google_entities"]),
            isAlexaRegistered: value["alexa_registered"]?.boolValue ?? false,
            alexaEntities: EntityDomainFilter(value: value["alexa_entities"]),
            preferences: CloudPreferences(value: value["prefs"]),
            remoteDomain: value["remote_domain"]?.stringValue,
            isRemoteConnected: value["remote_connected"]?.boolValue ?? false,
            remoteCertificate: value["remote_certificate"].flatMap(CloudCertificate.init(value:)),
            remoteCertificateStatus: value["remote_certificate_status"]?.stringValue
                .map { CloudCertificateStatus(rawValue: $0) ?? .unknown },
            hasActiveSubscription: value["active_subscription"]?.boolValue ?? false,
            isOnboardingPostponed: value["onboarding_postponed"]?.boolValue ?? false,
            isOnboardingCompleted: value["onboarding_completed"]?.boolValue ?? false
        )
    }

    /// Whether Alexa is on and given its entities by the YAML configuration, so that they are not
    /// the pages' to change (`alexaManual`).
    public var isAlexaManual: Bool {
        isLoggedIn && preferences.isAlexaEnabled && !alexaEntities.isEmpty
    }

    /// Whether Google is on and given its entities by the YAML configuration (`googleManual`).
    public var isGoogleManual: Bool {
        isLoggedIn && preferences.isGoogleEnabled && !googleEntities.isEmpty
    }

    /// The assistants entities can be exposed to (`getAvailableAssistants`): Assist where the
    /// server has it, and Cloud's where they are switched on.
    public func availableAssistants(components: Set<String>) -> [VoiceAssistant] {
        var assistants: [VoiceAssistant] = []
        if components.contains("conversation") {
            assistants.append(.assist)
        }
        if isLoggedIn {
            if preferences.isAlexaEnabled {
                assistants.append(.alexa)
            }
            if preferences.isGoogleEnabled {
                assistants.append(.googleAssistant)
            }
        }
        return assistants
    }
}
