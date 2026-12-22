import Foundation

/// What an installed app is doing (`AddonState` in `src/data/hassio/addon.ts`); `unknown` is one of
/// the Supervisor's own states, and what a state this version does not know reads as.
public enum AppState: String, CaseIterable, Sendable {
    case startup
    case started
    case stopped
    case error
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(AppState.init(rawValue:)) ?? .unknown
    }
}
