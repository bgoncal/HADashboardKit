import Foundation

/// The parts of a run's page, by the names the frontend gives its tabs (`TABS` of
/// `ha-automation-trace.ts` and `ha-script-trace.ts`).
public enum AutomationTraceTab: String, CaseIterable, Sendable {
    case details
    case timeline
    case logbook
    /// `automation_config` for an automation, `script_config` for a script.
    case config
    /// Only for a run of something made from a blueprint.
    case blueprint
    /// A tab this package does not know.
    case unknown

    public init(_ rawValue: String?) {
        switch rawValue {
        case "automation_config", "script_config": self = .config
        default: self = rawValue.flatMap(AutomationTraceTab.init(rawValue:)) ?? .unknown
        }
    }

    /// The tabs of a run's page, in the frontend's order: the blueprint's only when the run has
    /// one.
    public static func tabs(hasBlueprint: Bool) -> [AutomationTraceTab] {
        [.details, .timeline, .logbook, .config] + (hasBlueprint ? [.blueprint] : [])
    }
}
