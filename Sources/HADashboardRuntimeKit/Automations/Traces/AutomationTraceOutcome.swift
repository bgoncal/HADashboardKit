import Foundation

/// How a run ended, as the run picker and the last line of the timeline say it: the one the
/// frontend's `ha-trace-picker` and `hat-trace-timeline` work out from a trace's state, whether it
/// triggered, and why it stopped.
public enum AutomationTraceOutcome: String, CaseIterable, Sendable {
    case stillRunning
    case debugged
    case notTriggered
    case finished
    case aborted
    case cancelled
    case failedConditions
    case failedSingle
    case failedMaxRuns
    case error
    case unknownReason

    public init(state: AutomationTraceState, isNotTriggered: Bool, execution: AutomationTraceExecution?) {
        switch (state, isNotTriggered, execution) {
        case (.running, _, _): self = .stillRunning
        case (.debugged, _, _): self = .debugged
        case (_, true, _): self = .notTriggered
        case (_, _, .finished): self = .finished
        case (_, _, .aborted): self = .aborted
        case (_, _, .cancelled): self = .cancelled
        case (_, _, .failedConditions): self = .failedConditions
        case (_, _, .failedSingle): self = .failedSingle
        case (_, _, .failedMaxRuns): self = .failedMaxRuns
        case (_, _, .error): self = .error
        default: self = .unknownReason
        }
    }

    /// Whether the timeline's last line is drawn as an error: a run stopped by an exception, or for
    /// a reason the frontend does not know.
    public var isError: Bool {
        self == .error || self == .unknownReason
    }
}
