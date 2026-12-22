import Foundation

/// When in the system's start an app starts (`AddonStartup`). An app that runs `once` has no
/// watchdog.
public enum AppStartup: String, CaseIterable, Sendable {
    case initialize
    case system
    case services
    case application
    case once
    case unknown

    public init(_ text: String?) {
        self = text.flatMap(AppStartup.init(rawValue:)) ?? .unknown
    }
}
