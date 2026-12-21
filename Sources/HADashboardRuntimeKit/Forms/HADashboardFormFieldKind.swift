import Foundation

/// What a field of a form is: one of the frontend's `ha-form` schema types, or a selector.
public indirect enum HADashboardFormFieldKind: Equatable, Sendable {
    /// `string`: a line of text, of a format (`password`, `email`, `url`…) when one is given.
    case string(format: String?, autocomplete: String?)
    /// `integer`, between bounds when given.
    case integer(minimum: Double?, maximum: Double?)
    case float
    case boolean
    /// `select`: one of its options.
    case select(options: [HADashboardSelectOption])
    /// `multi_select`: any of its options, as a list.
    case multiSelect(options: [HADashboardSelectOption])
    /// `positive_time_period_dict`: a duration, as hours, minutes and seconds.
    case positiveTimePeriodDict
    /// `constant`: a value the form says and sends, not asked for.
    case constant(value: String?)
    case divider
    /// `grid`: fields side by side, their values in the form's own data when flattened.
    case grid(fields: [HADashboardFormField], flatten: Bool)
    /// `expandable`: a section that folds away, its values under its name unless flattened.
    case expandable(fields: [HADashboardFormField], title: String?, icon: String?, isExpanded: Bool, flatten: Bool)
    /// `optional_actions`: fields the user adds one by one.
    case optionalActions(fields: [HADashboardFormField], flatten: Bool)
    /// A field drawn by a selector.
    case selector(HADashboardSelector)
    /// A type this package does not know, kept by its name.
    case unknown(type: String)
}
