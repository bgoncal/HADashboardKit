import Foundation

/// How a condition of a field's `visible` compares another field's value: the frontend's
/// `HaFormConditionOperator`.
public enum HADashboardFormConditionOperator: String, CaseIterable, Sendable {
    case eq
    case notEq = "not_eq"
    case `in`
    case notIn = "not_in"
    case exists
    case notExists = "not_exists"
    case unknown
}
