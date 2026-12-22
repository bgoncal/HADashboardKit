import Foundation

/// What a date and time helper asks for: the radio of `ha-input_datetime-form`, which writes the
/// helper's `has_date` and `has_time`.
public enum RegistriesHelperDateTimeMode: String, CaseIterable, Sendable {
    case date
    case time
    case datetime
    case unknown

    /// The radio a helper shows: a helper with neither a date nor a time shows a date.
    public init(hasDate: Bool, hasTime: Bool) {
        self = hasTime && hasDate ? .datetime : hasTime ? .time : .date
    }

    public var hasDate: Bool {
        self == .date || self == .datetime
    }

    public var hasTime: Bool {
        self == .time || self == .datetime
    }
}
