import Foundation

/// What an app's page says about it in a row of chips, each explained when chosen
/// (`AddonCapability`, the ids of the chips in `supervisor-app-info.ts`), in the order they show.
public enum AppCapability: String, CaseIterable, Sendable {
    case stage
    case rating
    case hostNetwork = "host_network"
    case fullAccess = "full_access"
    case homeAssistantAPI = "homeassistant_api"
    case supervisorAPI = "hassio_api"
    case dockerAPI = "docker_api"
    case hostPID = "host_pid"
    case appArmor = "apparmor"
    case authAPI = "auth_api"
    case ingress
    case signed
    case unknown

    /// The best security rating an app can have (`MAX_RATING`).
    public static let maximumRating = 8
}
