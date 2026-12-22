import Foundation

/// The variables one run of a step changed, for the "Changed variables" tab of its details.
public struct AutomationTraceStepVariables: Identifiable, Equatable, Sendable {
    public let id: Int
    /// Which turn of a repeat this is, for a step that ran several times.
    public let iteration: Int?
    /// `changed_variables`, as written; `nil` when the step changed none.
    public let variables: HADashboardValue?

    public init(id: Int, iteration: Int? = nil, variables: HADashboardValue? = nil) {
        self.id = id
        self.iteration = iteration
        self.variables = variables
    }
}
