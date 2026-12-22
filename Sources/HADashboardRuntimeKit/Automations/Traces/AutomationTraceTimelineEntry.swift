import Foundation

/// A line of a trace's timeline, as the frontend's `hat-trace-timeline` draws its `ha-timeline`s.
public struct AutomationTraceTimelineEntry: Identifiable, Equatable, Sendable {
    /// The line's place in the timeline.
    public let id: Int
    public let kind: AutomationTraceTimelineEntryKind
    /// The line's dot; `nil` for a line without one, which only says how long passed.
    public let icon: AutomationTraceTimelineIcon?
    /// What the line says, a line of text each.
    public let lines: [String]
    /// More of the same the line folds away under "Show n more items".
    public let moreLines: [String]
    /// A step that is disabled, which the line says after its text.
    public let isDisabled: Bool
    /// A run stopped by an error, drawn as one.
    public let isError: Bool
    /// The error a run stopped on, under the last line.
    public let detail: String?
    /// The run of the script or automation the step started, which the line links to.
    public let child: AutomationTraceID?

    public init(
        id: Int,
        kind: AutomationTraceTimelineEntryKind,
        icon: AutomationTraceTimelineIcon?,
        lines: [String],
        moreLines: [String] = [],
        isDisabled: Bool = false,
        isError: Bool = false,
        detail: String? = nil,
        child: AutomationTraceID? = nil
    ) {
        self.id = id
        self.kind = kind
        self.icon = icon
        self.lines = lines
        self.moreLines = moreLines
        self.isDisabled = isDisabled
        self.isError = isError
        self.detail = detail
        self.child = child
    }

    /// The path of the step the line is about, for one that is about a step.
    public var path: String? {
        if case let .step(path) = kind {
            return path
        }
        return nil
    }
}
