import Foundation

/// Which of its configurations the running HTTP server was started with (`ActiveConfigType`).
public enum HTTPActiveConfigType: String, CaseIterable, Sendable {
    case stable
    case pending
    /// The saved configuration could not be applied: the built-in one runs.
    case `default`
    /// As ``default``, on the previous default port because the default one was taken.
    case defaultLegacyPort = "default_legacy_port"
    case unknown

    /// Whether the server fell back on its built-in configuration.
    public var isFallback: Bool {
        self == .default || self == .defaultLegacyPort
    }
}
