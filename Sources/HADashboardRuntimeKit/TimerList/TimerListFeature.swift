import Foundation

/// What a timer list lets be done to its timers, as its `supported_features` bits say
/// (`TimerListEntityFeature`).
public enum TimerListFeature: Int, CaseIterable, Sendable {
    case createTimer = 1
    case pauseTimer = 2
    case cancelTimer = 4
    case addTime = 8
    case removeTimer = 16
    case finishTimer = 32

    /// Whether a list's features include this one.
    public func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
