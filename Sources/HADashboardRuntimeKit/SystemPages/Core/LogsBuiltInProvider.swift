import Foundation

/// Whose logs the logs page shows besides the apps': the frontend's `logProviders`
/// (`ha-config-logs.ts`). Only Home Assistant Core's exist on a server without a Supervisor.
public enum LogsBuiltInProvider: String, CaseIterable, Sendable {
    case core
    case supervisor
    case host
    case dns
    case audio
    case multicast

    /// The provider's name, which the frontend does not translate.
    public var name: String {
        switch self {
        case .core: "Home Assistant Core"
        case .supervisor: "Supervisor"
        case .host: "Host"
        case .dns: "DNS"
        case .audio: "Audio"
        case .multicast: "Multicast"
        }
    }
}
