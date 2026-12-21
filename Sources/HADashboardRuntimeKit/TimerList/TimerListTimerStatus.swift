import Foundation

/// Where a timer of a timer list is: `TimerListTimerStatus`.
public enum TimerListTimerStatus: String, CaseIterable, Sendable {
    case active
    case paused
    case finished
    case cancelled
    /// One the server added after this was written: not shown.
    case unknown

    public init(value: String?) {
        self = value.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// Finished first, as they need attention, then running, then paused: `STATUS_ORDER`.
    var order: Int {
        switch self {
        case .finished: 0
        case .active: 1
        case .paused: 2
        case .cancelled: 3
        case .unknown: 4
        }
    }
}
