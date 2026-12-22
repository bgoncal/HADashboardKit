import Foundation

/// How a field of a helper form writes its value into the helper when it is changed, as each
/// form's `_valueChanged` and its like do.
enum RegistriesHelperFieldRule: Equatable, Sendable {
    /// A text: set as typed, the key taken out when emptied.
    case text
    /// A number of `ha-input_number-form`: `Number(value)`, so `0` when emptied.
    case numberOrZero
    /// A number of the other forms: the key taken out when emptied.
    case numberOrRemoved
    /// A switch or a checkbox.
    case flag
    /// One of a radio group's options, by its value.
    case choice
    /// A list of texts.
    case list
    /// A duration, as its hours, minutes and seconds.
    case duration
    /// The toggle's radio: `initial` taken out to restore, else `true` or `false`.
    case initialState
    /// The date and time radio: `has_date` and `has_time`, both written.
    case dateTimeMode

    /// Writes what a field holds into the helper.
    func write(_ value: HADashboardValue?, as key: String, into item: inout [String: HADashboardValue]) {
        switch self {
        case .text:
            let text = value?.stringValue ?? ""
            item[key] = text.isEmpty ? nil : .string(text)
        case .numberOrZero:
            item[key] = .number(value?.doubleValue ?? 0)
        case .numberOrRemoved:
            item[key] = value?.doubleValue.map(HADashboardValue.number)
        case .flag:
            item[key] = .bool(value?.boolValue ?? false)
        case .choice:
            if let choice = value?.stringValue {
                item[key] = .string(choice)
            }
        case .list:
            item[key] = .array((value?.stringArrayValue ?? []).map(HADashboardValue.string))
        case .duration:
            item[key] = value?.objectValue.map(HADashboardValue.object)
        case .initialState:
            switch value?.stringValue.flatMap(RegistriesHelperInitialState.init(rawValue:)) {
            case .on: item[key] = .bool(true)
            case .off: item[key] = .bool(false)
            case .restore: item[key] = nil
            case .unknown, nil: break
            }
        case .dateTimeMode:
            if let mode = value?.stringValue.flatMap(RegistriesHelperDateTimeMode.init(rawValue:)), mode != .unknown {
                item["has_time"] = .bool(mode.hasTime)
                item["has_date"] = .bool(mode.hasDate)
            }
        }
    }
}
