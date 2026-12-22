import Foundation

/// Why a run stopped (a trace's `script_execution`). A run that has not stopped has none.
public enum AutomationTraceExecution: String, CaseIterable, Sendable {
    /// The actions were not run because the automation's conditions did not hold.
    case failedConditions = "failed_conditions"
    /// The actions were not run because the mode is single and a run was going.
    case failedSingle = "failed_single"
    /// The actions were not run because as many runs as allowed were going.
    case failedMaxRuns = "failed_max_runs"
    /// Every step finished.
    case finished
    /// The run stopped itself: a condition that fails, a wait that times out.
    case aborted
    /// The run stopped on an exception.
    case error
    /// The run was stopped from outside: the server shutting down, a restart of the run.
    case cancelled
    /// A trigger saw a change that mattered and decided not to fire.
    case notTriggered = "not_triggered"
    /// A script called itself, directly or through another.
    case disallowedRecursionDetected = "disallowed_recursion_detected"
    /// A reason this package does not know.
    case unknown

    public init(_ rawValue: String) {
        self = AutomationTraceExecution(rawValue: rawValue) ?? .unknown
    }
}
