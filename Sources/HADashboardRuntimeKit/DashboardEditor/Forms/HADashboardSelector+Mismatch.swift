import HADashboardKit

extension HADashboardSelector {
    /// The kind of value the selector needed when it cannot show the one it is given, `nil` when it
    /// can. As lenient as the frontend's editors: a number is a text, and a text a number is written
    /// as is one.
    func mismatch(of value: HADashboardValue) -> DashboardConfigValueKind? {
        switch self {
        case .boolean:
            return value.boolValue == nil ? .boolean : nil
        case .number:
            return value.doubleValue == nil ? .number : nil
        case let .entity(entity):
            return entity.isMultiple ? list(value) : scalar(value)
        case let .select(select), let .buttonToggle(select):
            return select.isMultiple ? list(value) : scalar(value)
        case let .state(state):
            return state.isMultiple ? list(value) : scalar(value)
        case let .area(place), let .floor(place):
            return place.isMultiple ? list(value) : scalar(value)
        case let .text(text):
            return text.isMultiple ? list(value) : scalar(value)
        case .attribute, .icon, .navigation, .template, .theme, .timezone, .uiColor:
            return scalar(value)
        case .uiAction, .target:
            return value.objectValue == nil ? .object : nil
        case .uiCardFeatures, .uiCondition:
            return value.arrayValue == nil ? .array : nil
        case let .object(options):
            guard options["fields"] != nil else {
                return nil
            }
            if options["multiple"]?.boolValue == true {
                return value.arrayValue == nil ? .array : nil
            }
            return value.objectValue == nil ? .object : nil
        case let .unknown(type, _):
            return (DashboardEditorSelectorType(rawValue: type) ?? .unknown).mismatch(of: value)
        default:
            return nil
        }
    }

    private func scalar(_ value: HADashboardValue) -> DashboardConfigValueKind? {
        value.arrayValue != nil || value.objectValue != nil ? .string : nil
    }

    private func list(_ value: HADashboardValue) -> DashboardConfigValueKind? {
        value.objectValue != nil ? .array : nil
    }
}
