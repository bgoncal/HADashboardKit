import HADashboardKit

/// What is known of a condition right now (`LiveTestState`).
public enum DashboardConditionState: String, Sendable {
    case pass, fail
    /// Only the server can say.
    case unknown
    /// It lacks what it asks for.
    case invalid

    public init(_ condition: HADashboardValue, in context: HADashboardConditionContext) {
        guard Self.isValid(condition) else {
            self = .invalid
            return
        }
        self = Self.evaluate(HADashboardCondition(value: condition), in: context)
    }

    /// What several conditions that must all hold say together. None at all hold.
    public init(all conditions: [HADashboardValue], in context: HADashboardConditionContext) {
        guard conditions.allSatisfy(Self.isValid) else {
            self = .invalid
            return
        }
        self = Self.all(conditions.map { Self.evaluate(HADashboardCondition(value: $0), in: context) })
    }

    private static func all(_ states: [DashboardConditionState]) -> DashboardConditionState {
        states.contains(.fail) ? .fail : states.contains(.unknown) ? .unknown : .pass
    }

    private static func evaluate(
        _ condition: HADashboardCondition,
        in context: HADashboardConditionContext
    ) -> DashboardConditionState {
        switch condition {
        case let .and(conditions):
            return all(conditions.map { evaluate($0, in: context) })
        case let .or(conditions):
            guard !conditions.isEmpty else {
                return .pass
            }
            let states = conditions.map { evaluate($0, in: context) }
            return states.contains(.pass) ? .pass : states.contains(.unknown) ? .unknown : .fail
        case let .not(conditions):
            let states = conditions.map { evaluate($0, in: context) }
            return states.contains(.pass) ? .fail : states.contains(.unknown) ? .unknown : .pass
        case .location, .unknown:
            return .unknown
        default:
            return condition.isMet(in: context) ? .pass : .fail
        }
    }

    /// `validateConditionalConfig`: whether a condition says all it has to.
    static func isValid(_ condition: HADashboardValue) -> Bool {
        func has(_ key: String) -> Bool {
            condition[key].map { !$0.isNull } ?? false
        }
        switch DashboardConditionType(condition) {
        case .state:
            return has("state") || has("state_not")
        case .numericState:
            return has("above") || has("below")
        case .screen:
            return has("media_query")
        case .time:
            let after = condition["after"]?.stringValue ?? ""
            let before = condition["before"]?.stringValue ?? ""
            let days = condition["weekdays"]?.arrayValue ?? []
            return !(after.isEmpty && before.isEmpty && days.isEmpty) && (after.isEmpty || after != before)
        case .user:
            return has("users")
        case .location:
            if has("locations"), has("target") || has("match_mode") {
                return false
            }
            return has("locations") || has("target") || condition["away"]?.boolValue == true
        case .viewColumns:
            return has("min") || has("max")
        case .and, .not, .or:
            guard has("conditions") else {
                return false
            }
            return (condition["conditions"]?.arrayValue ?? []).allSatisfy(isValid)
        case .template, .sun, .zone, .device, .unknown:
            return true
        }
    }
}
