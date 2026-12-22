import Foundation

/// How a grid connection's or a battery's power is measured (`PowerType` of the frontend's
/// `power-config.ts`), by the value of the choice.
public enum EnergyPowerType: String, CaseIterable, Sendable {
    case none
    /// One sensor: positive when importing or discharging.
    case standard
    /// One sensor with the signs the other way round.
    case inverted
    /// One sensor for each direction.
    case twoSensors = "two_sensors"

    /// The fields of `power_config` the type fills, in the order the editor shows them.
    public var keys: [String] {
        switch self {
        case .none: []
        case .standard: ["stat_rate"]
        case .inverted: ["stat_rate_inverted"]
        case .twoSensors: ["stat_rate_from", "stat_rate_to"]
        }
    }
}
