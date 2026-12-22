import Foundation

/// What a step's details say of one time a path ran: a block of the frontend's
/// `ha-trace-path-details`.
public struct AutomationTraceStepPart: Identifiable, Equatable, Sendable {
    public let id: Int
    /// What the step is, over the block: what the editors call it for the step picked, the rest
    /// of the path for what ran under it.
    public let heading: String?
    /// Whether the heading is what the step is called, rather than a path under it.
    public let isMainHeading: Bool
    /// Which turn of a repeat this is, for a path that ran several times.
    public let iteration: Int?
    /// What a condition under the step checks, as the editors say it.
    public let nestedCondition: String?
    /// A step skipped because it is disabled: nothing else is said of it.
    public let isDisabled: Bool
    public let executed: Date
    /// The run of the script or automation the step started.
    public let child: AutomationTraceID?
    public let error: String?
    public let templateErrors: [String]
    public let result: HADashboardValue?
    /// Whatever else the server wrote of the step.
    public let rest: HADashboardValue?
    /// The entity a condition's step checked.
    public let tracedEntityId: String?

    public init(
        id: Int,
        heading: String? = nil,
        isMainHeading: Bool = false,
        iteration: Int? = nil,
        nestedCondition: String? = nil,
        isDisabled: Bool = false,
        executed: Date,
        child: AutomationTraceID? = nil,
        error: String? = nil,
        templateErrors: [String] = [],
        result: HADashboardValue? = nil,
        rest: HADashboardValue? = nil,
        tracedEntityId: String? = nil
    ) {
        self.id = id
        self.heading = heading
        self.isMainHeading = isMainHeading
        self.iteration = iteration
        self.nestedCondition = nestedCondition
        self.isDisabled = isDisabled
        self.executed = executed
        self.child = child
        self.error = error
        self.templateErrors = templateErrors
        self.result = result
        self.rest = rest
        self.tracedEntityId = tracedEntityId
    }
}
