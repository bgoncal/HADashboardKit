import Foundation

/// What a change of the state of a server's core means for what is shown of its startup
/// (`StartupTransition`).
public enum StartupTransition: String, CaseIterable, Sendable {
    /// The server is starting: say so.
    case show
    /// The server has started: say that instead.
    case finish
    /// Nothing changes.
    case none

    /// `startupTransition`: what going from one state to another means.
    ///
    /// - Parameter old: the state before; `nil` when none was known, as when the app has just
    ///   connected.
    public init(from old: ServerCoreState?, to new: ServerCoreState) {
        if old == new {
            self = .none
        } else if new == .notRunning || new == .starting {
            // The startup is not over while starting, so what was shown from not running stays.
            self = old == .notRunning ? .none : .show
        } else if new == .running, old == .notRunning || old == .starting {
            self = .finish
        } else {
            self = .none
        }
    }
}
