import Foundation

/// Whether a run an automation or script is traced through is still going (a trace's `state`).
public enum AutomationTraceState: String, CaseIterable, Sendable {
    case running
    case stopped
    case debugged
    /// A state this package does not know.
    case unknown

    public init(_ rawValue: String?) {
        self = rawValue.flatMap(AutomationTraceState.init(rawValue:)) ?? .unknown
    }
}
