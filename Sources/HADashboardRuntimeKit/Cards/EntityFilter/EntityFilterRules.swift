import Foundation

/// Which entities an `entity-filter` card lets through to the card it shows: those that exist and
/// meet their conditions, or the card's, or pass one of the state filters
/// (`hui-entity-filter-card`'s `update`).
public enum EntityFilterRules {
    /// The entries of the card's `entities` that pass, as they were written, in their order.
    ///
    /// - Parameter context: The conditions' context, for everything but the entity, which each
    ///   condition without one of its own is about.
    public static func passing(
        _ card: HADashboardEntityFilterCard,
        rawEntities: [HADashboardValue],
        context: HADashboardConditionContext
    ) -> [HADashboardValue] {
        zip(card.entities, rawEntities).filter { entity, _ in
            passes(entity, card: card, context: context)
        }.map(\.1)
    }

    static func passes(
        _ entity: HADashboardFilterEntity,
        card: HADashboardEntityFilterCard,
        context: HADashboardConditionContext
    ) -> Bool {
        guard let state = context.state(entity.entity) else {
            return false
        }
        let conditions = entity.conditions.isEmpty ? card.conditions : entity.conditions
        if !conditions.isEmpty, entity.stateFilter == nil {
            var context = context
            context.entityId = entity.entity
            return conditions.areMet(in: context)
        }
        if let filters = entity.stateFilter ?? card.stateFilter {
            return filters.contains { filter in
                let value = filter.attribute.map { context.attribute(entity.entity, $0) } ?? state
                return passes(filter, value: value)
            }
        }
        return true
    }

    /// Whether a state, or an attribute's value, passes a legacy state filter
    /// (`evaluateStateFilter`): compared as numbers when both are, else as text.
    static func passes(_ filter: HADashboardStateFilter, value: String?) -> Bool {
        let comparison = filter.comparison ?? "=="
        let expected = filter.values.first
        switch comparison {
        case "==", "!=":
            guard let expected else {
                return comparison == "!="
            }
            let isEqual: Bool = if let lhs = value.flatMap(Self.number), let rhs = Self.number(expected) {
                lhs == rhs
            } else {
                value == expected
            }
            return comparison == "==" ? isEqual : !isEqual
        case "<", "<=", ">", ">=":
            guard let value, let expected else {
                return false
            }
            let order: ComparisonResult = if let lhs = Self.number(value), let rhs = Self.number(expected) {
                lhs < rhs ? .orderedAscending : lhs > rhs ? .orderedDescending : .orderedSame
            } else {
                value.compare(expected)
            }
            switch comparison {
            case "<": return order == .orderedAscending
            case "<=": return order != .orderedDescending
            case ">": return order == .orderedDescending
            default: return order != .orderedAscending
            }
        case "in":
            return value.map(filter.values.contains) ?? false
        case "not in":
            return !(value.map(filter.values.contains) ?? false)
        case "regex":
            guard let pattern = expected, let value,
                  let expression = try? NSRegularExpression(pattern: pattern) else {
                return false
            }
            return expression.firstMatch(in: value, range: NSRange(value.startIndex..., in: value)) != nil
        default:
            return false
        }
    }

    private static func number(_ text: String) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? nil : Double(trimmed)
    }
}
