import Foundation

/// What one step of a run left in its trace (`ActionTraceStep`): when it ran, what it answered,
/// the variables it changed and what went wrong. A step that ran several times (in a repeat) has
/// one of these for each.
public struct AutomationTraceStep: Equatable, Sendable {
    public let path: String
    public let timestamp: Date
    public let error: String?
    public let templateErrors: [String]
    /// `changed_variables`, as written. `nil` when the step changed none.
    public let changedVariables: HADashboardValue?
    /// `result`, as written: `{"result": false}` for a condition, `{"choice": 1}` for a choose…
    public let result: HADashboardValue?
    /// The run of the script or automation the step started.
    public let child: AutomationTraceID?
    /// Whatever else the server wrote of the step, as written. `nil` when nothing.
    public let rest: HADashboardValue?

    public init(
        path: String,
        timestamp: Date,
        error: String? = nil,
        templateErrors: [String] = [],
        changedVariables: HADashboardValue? = nil,
        result: HADashboardValue? = nil,
        child: AutomationTraceID? = nil,
        rest: HADashboardValue? = nil
    ) {
        self.path = path
        self.timestamp = timestamp
        self.error = error
        self.templateErrors = templateErrors
        self.changedVariables = changedVariables
        self.result = result
        self.child = child
        self.rest = rest
    }

    /// Reads a step. `nil` when it has no time.
    public init?(_ value: HADashboardValue, path: String) {
        guard let timestamp = AutomationTraceDate.date(value["timestamp"]) else {
            return nil
        }
        let known: Set = ["path", "timestamp", "result", "error", "template_errors", "changed_variables", "child_id"]
        let rest = (value.objectValue ?? [:]).filter { !known.contains($0.key) }
        let variables = value["changed_variables"]
        self.init(
            path: value["path"]?.stringValue ?? path,
            timestamp: timestamp,
            error: value["error"]?.stringValue,
            templateErrors: value["template_errors"]?.arrayValue?.compactMap(\.stringValue) ?? [],
            changedVariables: variables?.objectValue?.isEmpty == false ? variables : nil,
            result: value["result"],
            child: AutomationTraceID(value["child_id"]),
            rest: rest.isEmpty ? nil : .object(rest)
        )
    }

    /// Whether the step was skipped because it is disabled (`result.enabled` is `false`).
    public var isDisabled: Bool {
        result?["enabled"]?.boolValue == false
    }

    /// Which turn of a repeat the step is: the one the trace recorded when it did (a repeat only
    /// keeps its last turns), else its place among the turns kept.
    public func iteration(at index: Int) -> Int {
        changedVariables?["repeat"]?["index"]?.intValue ?? index + 1
    }
}
