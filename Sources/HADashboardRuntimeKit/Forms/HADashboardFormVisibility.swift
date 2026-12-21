import Foundation

/// Whether a field of a form shows, from its `visible` and the form's data: the frontend's
/// `isVisible` (`ha-form/conditions.ts`).
///
/// `visible` is `true` or `false`, a condition on another field's value, or `and`, `or` and `not`
/// of them; a list of them must all hold.
public enum HADashboardFormVisibility {
    public static func isVisible(_ visible: HADashboardValue?, data: [String: HADashboardValue]) -> Bool {
        guard let visible else {
            return true
        }
        if let flag = visible.boolValue {
            return flag
        }
        return (visible.arrayValue ?? [visible]).allSatisfy { holds($0, data: data) }
    }

    private static func holds(_ condition: HADashboardValue, data: [String: HADashboardValue]) -> Bool {
        if let combination = condition["condition"]?.stringValue {
            let conditions = condition["conditions"]?.arrayValue ?? []
            switch combination {
            case "and": return conditions.allSatisfy { holds($0, data: data) }
            case "or": return conditions.contains { holds($0, data: data) }
            case "not": return !conditions.contains { holds($0, data: data) }
            default: return false
            }
        }
        guard let field = condition["field"]?.stringValue else {
            return false
        }
        let actual = data[field]
        let expected = condition["value"]
        let isEmpty = actual == nil || actual == .null || actual == .string("")
        let `operator` = condition["operator"]?.stringValue
            .map { HADashboardFormConditionOperator(rawValue: $0) ?? .unknown } ?? .eq
        switch `operator` {
        case .eq: return actual == expected
        case .notEq: return actual != expected
        case .in: return expected?.arrayValue.map { list in actual.map(list.contains) ?? false } ?? false
        case .notIn: return expected?.arrayValue.map { list in !(actual.map(list.contains) ?? false) } ?? false
        case .exists: return !isEmpty
        case .notExists: return isEmpty
        case .unknown: return false
        }
    }
}
