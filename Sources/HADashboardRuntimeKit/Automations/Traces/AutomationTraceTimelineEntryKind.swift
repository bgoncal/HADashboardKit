import Foundation

/// What a line of a trace's timeline is.
public enum AutomationTraceTimelineEntryKind: Equatable, Sendable {
    /// A step of the run, by its path, which picking the line selects.
    case step(path: String)
    /// How long passed since the line before, when more than a second.
    case timePassed
    /// What the logbook says happened between two steps.
    case logbook
    /// The last line: how the run ended.
    case footer
}
