import Foundation

/// The parts of a step's details, by the names the frontend gives its tabs (`TRACE_PATH_TABS`).
public enum AutomationTraceStepTab: String, CaseIterable, Sendable {
    case stepConfig = "step_config"
    case changedVariables = "changed_variables"
    case logbook
    /// A tab this package does not know.
    case unknown

    public init(_ rawValue: String?) {
        self = rawValue.flatMap(AutomationTraceStepTab.init(rawValue:)) ?? .unknown
    }

    /// The tabs of a step's details, in the frontend's order.
    public static let tabs: [AutomationTraceStepTab] = [.stepConfig, .changedVariables, .logbook]
}
