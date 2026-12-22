import Foundation

/// What the details of a step of a run say: the frontend's `ha-trace-path-details`, which shows
/// the step picked on its graph. There is no graph here: a step is picked from a list of the
/// paths the graph would make a node of (``AutomationTrace/nodePaths``).
public struct AutomationTraceStepDetails: Equatable, Sendable {
    /// Whether the step is the trigger of a run that only records it did not fire, which the
    /// details explain.
    public let showsNotTriggeredNotice: Bool
    /// What the details say instead of the step's runs, for a step with none.
    public let message: String?
    /// What ran at the step and under it, a block for each time.
    public let parts: [AutomationTraceStepPart]
    /// The step as it is written in the configuration; `nil` when the path leads nowhere.
    public let config: HADashboardValue?
    /// The variables each run of the step changed; empty for a step that did not run.
    public let variables: [AutomationTraceStepVariables]

    /// - Parameter describe: what the editors call a trigger, a condition or an action.
    public init(
        trace: AutomationTrace,
        path: String,
        strings: AutomationsTraceStrings = AutomationsTraceStrings(),
        describe: (HADashboardValue, AutomationElementKind) -> String
    ) {
        let config = trace.data(at: path)
        self.config = config
        let pathParts = path.components(separatedBy: "/")
        let steps = trace.steps(at: path)
        self.showsNotTriggeredNotice = trace.summary.isNotTriggered && AutomationTracePath.isTrigger(path)
            && !steps.isEmpty
        self.variables = steps.enumerated().map { index, step in
            AutomationTraceStepVariables(
                id: index,
                iteration: steps.count > 1 ? step.iteration(at: index) : nil,
                variables: step.changedVariables
            )
        }

        // No step is traced for a choose's default branch, only those inside it: the choose's own
        // step says the default was taken.
        if pathParts.last == "default",
           trace.steps(at: pathParts.dropLast().joined(separator: "/")).first?.result?["choice"]
           == .string("default") {
            self.message = strings.pathDefaultActionExecuted
            self.parts = []
            return
        }
        guard !steps.isEmpty else {
            self.message = strings.pathNoFurtherExecution
            self.parts = []
            return
        }
        self.message = nil

        let nodes = Set(trace.nodePaths)
        var parts: [AutomationTraceStepPart] = []
        var isActive = false
        // Everything traced from the step to the next one the graph would draw.
        for current in trace.paths {
            if isActive {
                if nodes.contains(current) {
                    break
                }
            } else if current == path {
                isActive = true
            } else {
                continue
            }
            let nestedPath = current == path ? "" : String(current.dropFirst(path.count + 1))
            let detail = AutomationTracePath.nestedStepConfig(config, path: nestedPath)
            let tracedEntityId = AutomationTracePath.tracedEntityId(detail, path: nestedPath)
            let runs = trace.steps(at: current)
            for (index, step) in runs.enumerated() {
                let heading: String? = if current != path {
                    nestedPath
                } else if let alias = detail?["alias"]?.stringValue, !alias.isEmpty {
                    alias
                } else if Self.isChooseOption(pathParts) {
                    strings.chooseOption(pathParts.last ?? "")
                } else {
                    detail.map { describe($0, AutomationTracePath.kind(of: path)) }
                }
                parts.append(AutomationTraceStepPart(
                    id: parts.count,
                    heading: heading,
                    isMainHeading: current == path,
                    iteration: runs.count > 1 ? step.iteration(at: index) : nil,
                    nestedCondition: nestedPath.contains("condition") ? detail.map { describe($0, .condition) } : nil,
                    isDisabled: step.isDisabled,
                    executed: step.timestamp,
                    child: step.child,
                    error: step.error,
                    templateErrors: step.templateErrors,
                    result: step.result,
                    rest: step.rest,
                    tracedEntityId: tracedEntityId
                ))
            }
        }
        self.parts = parts
    }

    /// Whether a path is one of a choose's options: `…/choose/<n>`.
    public static func isChooseOption(_ parts: [String]) -> Bool {
        parts.count >= 2 && parts[parts.count - 2] == "choose" && Int(parts[parts.count - 1]) != nil
    }
}

public extension AutomationTrace {
    /// The parts of a path that lists steps the frontend's graph draws a node for.
    private static let nodeLists: Set = [
        "trigger", "condition", "action", "sequence", "then", "else", "default", "parallel", "on_complete",
        "on_timeout", "choose",
    ]

    /// Whether the frontend's graph would draw a node for a path: the trigger, a condition or an
    /// action of the top lists, an option of a choose, and the actions of a branch. What is traced
    /// under one of them (each entity of a condition, an option's conditions, the conditions of an
    /// `if` or a repeat) is part of its details.
    static func isNode(_ path: String) -> Bool {
        let parts = path.components(separatedBy: "/")
        if parts == ["trigger"] {
            return true
        }
        guard parts.count >= 2, Int(parts[parts.count - 1]) != nil else {
            return false
        }
        // `if/condition/0` is one of the `if`'s conditions, not a step of its own.
        if parts.count >= 3, parts[parts.count - 2] == "condition", parts[parts.count - 3] == "if" {
            return false
        }
        return nodeLists.contains(parts[parts.count - 2])
    }

    /// The paths the run reached that a step's details can be read of, in the order it reached
    /// them.
    var nodePaths: [String] {
        paths.filter(Self.isNode)
    }
}
