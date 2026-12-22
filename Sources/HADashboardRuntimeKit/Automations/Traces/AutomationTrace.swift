import Foundation

/// One run of an automation or script, step by step, as `trace/get` answers it
/// (`AutomationTraceExtended`, `ScriptTraceExtended`).
///
/// The server writes the steps as a mapping from path to what ran there, in the order the run
/// reached them, which the frontend relies on. ``HADashboardValue`` does not keep the order of a
/// mapping's keys, so the order is found again from when each path was first reached: steps are
/// timed to the microsecond, and two at the same moment are put trigger first, a step before what
/// is under it, and by their place otherwise.
public struct AutomationTrace: Equatable, Sendable {
    public let summary: AutomationTraceSummary
    /// The paths the run reached, in the order it reached them.
    public let paths: [String]
    private let stepsByPath: [String: [AutomationTraceStep]]
    /// The configuration the run was traced on.
    public let config: HADashboardValue
    /// What the automation or script is written as when it is made from a blueprint.
    public let blueprintInputs: HADashboardValue?
    /// The id of the context the run acted in, which names what it did in the logbook.
    public let contextId: String?

    public init(
        summary: AutomationTraceSummary,
        steps: [String: [AutomationTraceStep]],
        config: HADashboardValue,
        blueprintInputs: HADashboardValue? = nil,
        contextId: String? = nil
    ) {
        self.summary = summary
        self.stepsByPath = steps.filter { !$0.value.isEmpty }
        self.paths = Self.ordered(stepsByPath)
        self.config = config
        self.blueprintInputs = blueprintInputs
        self.contextId = contextId
    }

    /// Reads a run. `nil` when it is not one.
    public init?(_ value: HADashboardValue) {
        guard let summary = AutomationTraceSummary(value) else {
            return nil
        }
        var steps: [String: [AutomationTraceStep]] = [:]
        for (path, list) in value["trace"]?.objectValue ?? [:] {
            steps[path] = (list.arrayValue ?? []).compactMap { AutomationTraceStep($0, path: path) }
        }
        self.init(
            summary: summary,
            steps: steps,
            config: value["config"] ?? .object([:]),
            blueprintInputs: value["blueprint_inputs"],
            contextId: value["context"]?["id"]?.stringValue
        )
    }

    /// What ran at a path, once for each time it ran. Empty for a path the run did not reach.
    public func steps(at path: String) -> [AutomationTraceStep] {
        stepsByPath[path] ?? []
    }

    /// The path of the run's trigger: `trigger/0`, or `trigger` for a run started by hand.
    public var triggerPath: String? {
        paths.first(where: AutomationTracePath.isTrigger)
    }

    /// What a path leads to in the run's configuration; `nil` when it cannot be followed.
    public func data(at path: String) -> HADashboardValue? {
        (try? AutomationTracePath.data(in: config, at: path)) ?? nil
    }

    static func ordered(_ steps: [String: [AutomationTraceStep]]) -> [String] {
        steps.keys.sorted { first, second in
            let firstTime = steps[first]?.first?.timestamp ?? .distantPast
            let secondTime = steps[second]?.first?.timestamp ?? .distantPast
            if firstTime != secondTime {
                return firstTime < secondTime
            }
            return isOrdered(first, before: second)
        }
    }

    /// Whether a path comes before another when nothing else tells: the trigger, then the
    /// conditions, then the rest; a path before those under it; numbers by their value.
    static func isOrdered(_ first: String, before second: String) -> Bool {
        let firstParts = first.components(separatedBy: "/")
        let secondParts = second.components(separatedBy: "/")
        let rank: (String) -> Int = { part in
            switch part {
            case "trigger": 0
            case "condition": 1
            default: 2
            }
        }
        if let firstTop = firstParts.first, let secondTop = secondParts.first, rank(firstTop) != rank(secondTop) {
            return rank(firstTop) < rank(secondTop)
        }
        for (firstPart, secondPart) in zip(firstParts, secondParts) where firstPart != secondPart {
            if let firstNumber = Int(firstPart), let secondNumber = Int(secondPart) {
                return firstNumber < secondNumber
            }
            return firstPart < secondPart
        }
        return firstParts.count < secondParts.count
    }
}
