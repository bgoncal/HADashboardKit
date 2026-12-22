import Foundation

/// What the editors follow on the server for as long as they show it, as the frontend subscribes
/// to it (`src/data/trigger.ts`, `condition.ts`, `automation.ts`).
public enum AutomationsServerSubscription: Equatable, Sendable {
    /// The triggers the integrations offer, with their target and fields:
    /// `trigger_platforms/subscribe`. Each message is the descriptions that changed, by key.
    case triggerPlatforms
    /// The conditions the integrations offer: `condition_platforms/subscribe`.
    case conditionPlatforms
    /// Tells each time a trigger fires, while the editor shows it: `subscribe_trigger`.
    case trigger(HADashboardValue, variables: HADashboardValue?)
    /// Tells whether a condition holds, each time that changes: `subscribe_condition`.
    case condition(HADashboardValue)

    /// The type of the subscription's command.
    public var command: String {
        switch self {
        case .triggerPlatforms: "trigger_platforms/subscribe"
        case .conditionPlatforms: "condition_platforms/subscribe"
        case .trigger: "subscribe_trigger"
        case .condition: "subscribe_condition"
        }
    }

    /// The fields the command is sent with, besides its type.
    public var body: HADashboardValue {
        switch self {
        case .triggerPlatforms, .conditionPlatforms:
            [:]
        case let .trigger(trigger, variables):
            .object(["trigger": trigger].merging(variables.map { ["variables": $0] } ?? [:]) { first, _ in first })
        case let .condition(condition):
            ["condition": condition]
        }
    }
}
