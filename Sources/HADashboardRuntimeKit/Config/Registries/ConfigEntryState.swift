import Foundation

/// Where an integration's entry is in being set up (`ConfigEntry.state`).
public enum ConfigEntryState: String, CaseIterable, Sendable {
    case loaded
    case setupError = "setup_error"
    case migrationError = "migration_error"
    case setupRetry = "setup_retry"
    case notLoaded = "not_loaded"
    case failedUnload = "failed_unload"
    case setupInProgress = "setup_in_progress"
    case unloadInProgress = "unload_in_progress"
    /// One the server added after this was written.
    case unknown

    public init(value: String?) {
        self = value.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// `ERROR_STATES`: the entry failed, which the integrations page says in red.
    public var isError: Bool {
        [.migrationError, .setupError, .setupRetry, .failedUnload].contains(self)
    }
}
