import Foundation

/// The `type` of a field of the frontend's `ha-form` schema. A field written with a `selector`
/// instead has none.
public enum HADashboardFormFieldType: String, CaseIterable, Sendable {
    case string
    case integer
    case float
    case boolean
    case select
    case multiSelect = "multi_select"
    case positiveTimePeriodDict = "positive_time_period_dict"
    case constant
    case divider
    case grid
    case expandable
    case optionalActions = "optional_actions"
    case unknown
}
