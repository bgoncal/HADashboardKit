import Foundation

/// What a toggle does each time Home Assistant starts: the radio of `ha-input_boolean-form`, which
/// writes the helper's `initial` (left out to restore, else `true` or `false`).
public enum RegistriesHelperInitialState: String, CaseIterable, Sendable {
    case restore
    case on
    case off
    case unknown

    /// The radio a toggle's `initial` shows.
    public init(initial: HADashboardValue?) {
        switch initial?.boolValue {
        case nil: self = .restore
        case true?: self = .on
        case false?: self = .off
        }
    }
}
