import Foundation

/// How long the server waits for the Supervisor's answer to a `supervisor/api` message.
public enum AppsRequestTimeout: String, CaseIterable, Sendable {
    /// The message has no `timeout`: the server gives up after its own ten seconds.
    case serverDefault
    /// The message says `timeout: null`: the server waits for as long as the Supervisor takes
    /// (an install, a start, a store reload).
    case unlimited
}
