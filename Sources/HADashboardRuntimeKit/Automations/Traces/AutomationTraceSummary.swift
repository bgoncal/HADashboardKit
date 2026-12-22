import Foundation

/// One run of an automation or script as `trace/list` answers it (`AutomationTrace`,
/// `ScriptTrace`): when it ran, whether it still does, and why it stopped.
public struct AutomationTraceSummary: Identifiable, Equatable, Sendable {
    public let domain: AutomationsItemDomain
    public let itemId: String
    public let runId: String
    public let state: AutomationTraceState
    /// Why the run stopped; `nil` while it runs.
    public let execution: AutomationTraceExecution?
    /// `script_execution` as written, which the timeline names when it does not know the reason.
    public let executionReason: String?
    public let start: Date
    /// When the run stopped; `nil` while it runs.
    public let finish: Date?
    /// The path of the last step the run reached.
    public let lastStep: String?
    public let error: String?
    /// A run that only records that a trigger saw a change and did not fire.
    public let isNotTriggered: Bool
    /// What triggered an automation, as the server describes it: "state of binary_sensor.door".
    public let trigger: String?

    public var id: String {
        runId
    }

    public init(
        domain: AutomationsItemDomain,
        itemId: String,
        runId: String,
        state: AutomationTraceState,
        execution: AutomationTraceExecution? = nil,
        executionReason: String? = nil,
        start: Date,
        finish: Date? = nil,
        lastStep: String? = nil,
        error: String? = nil,
        isNotTriggered: Bool = false,
        trigger: String? = nil
    ) {
        self.domain = domain
        self.itemId = itemId
        self.runId = runId
        self.state = state
        self.execution = execution
        self.executionReason = executionReason
        self.start = start
        self.finish = finish
        self.lastStep = lastStep
        self.error = error
        self.isNotTriggered = isNotTriggered
        self.trigger = trigger
    }

    /// Reads a run. `nil` when it has no id or no start.
    public init?(_ value: HADashboardValue) {
        guard let runId = value["run_id"]?.stringValue,
              let start = AutomationTraceDate.date(value["timestamp"]?["start"]) else {
            return nil
        }
        let reason = value["script_execution"]?.stringValue
        self.init(
            domain: AutomationsItemDomain(value["domain"]?.stringValue),
            itemId: value["item_id"]?.stringValue ?? "",
            runId: runId,
            state: AutomationTraceState(value["state"]?.stringValue),
            execution: reason.map(AutomationTraceExecution.init),
            executionReason: reason,
            start: start,
            finish: AutomationTraceDate.date(value["timestamp"]?["finish"]),
            lastStep: value["last_step"]?.stringValue,
            error: value["error"]?.stringValue,
            isNotTriggered: value["not_triggered"]?.boolValue ?? false,
            trigger: value["trigger"]?.stringValue
        )
    }

    /// The runs of a `trace/list` answer, newest first: the server lists them oldest first.
    public static func list(from value: HADashboardValue) -> [AutomationTraceSummary] {
        (value.arrayValue ?? []).compactMap(AutomationTraceSummary.init).reversed()
    }

    public var traceId: AutomationTraceID {
        AutomationTraceID(domain: domain, itemId: itemId, runId: runId)
    }

    public var outcome: AutomationTraceOutcome {
        AutomationTraceOutcome(state: state, isNotTriggered: isNotTriggered, execution: execution)
    }

    /// How long the run took, in seconds with two decimals, as the frontend writes it
    /// (`toFixed(2)`). `nil` while it runs.
    public var runtime: String? {
        finish.map { String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), $0.timeIntervalSince(start)) }
    }
}
