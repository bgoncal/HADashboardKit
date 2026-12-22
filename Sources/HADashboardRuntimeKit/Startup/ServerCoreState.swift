import Foundation

/// The state a server's core is in, as its configuration names it (`hass.config.state`, the
/// `CoreState` of Home Assistant).
public enum ServerCoreState: String, CaseIterable, Sendable {
    /// Its integrations are being set up.
    case notRunning = "NOT_RUNNING"
    /// Its integrations are set up, and what waits for the start is run.
    case starting = "STARTING"
    case running = "RUNNING"
    case stopping = "STOPPING"
    case finalWrite = "FINAL_WRITE"
    case stopped = "STOPPED"
    /// A state this version does not know.
    case unknown

    /// The state a configuration names.
    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
