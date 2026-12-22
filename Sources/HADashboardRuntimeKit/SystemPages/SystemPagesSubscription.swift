import Foundation

/// What the system's pages, the developer tools and the discovery browsers follow on the server
/// for as long as they are shown: one case per WebSocket subscription, with the fields it is
/// started with, as the frontend starts it.
public enum SystemPagesSubscription: Equatable, Sendable {
    // MARK: Backups

    /// What the backup manager does, step by step (`backup/subscribe_events`).
    case backupEvents

    // MARK: Core settings and logs

    // MARK: Machine: network, storage, hardware

    // MARK: Developer tools and discovery

    /// The message that starts the subscription: a call that only reads.
    public var call: SystemPagesServerCall {
        switch self {
        case .backupEvents:
            .read("backup/subscribe_events")
        }
    }
}
