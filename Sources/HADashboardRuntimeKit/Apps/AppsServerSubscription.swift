import Foundation

/// What the Apps pages listen to on the server.
public enum AppsServerSubscription: String, CaseIterable, Sendable {
    /// `supervisor/subscribe`: the Supervisor's events (`subscribeSupervisorEvents`), of which
    /// ``AppEvent`` reads the ones that change an app.
    case supervisorEvents = "supervisor/subscribe"

    /// The WebSocket message that subscribes.
    public var webSocketMessage: HADashboardValue {
        ["type": .string(rawValue)]
    }
}
