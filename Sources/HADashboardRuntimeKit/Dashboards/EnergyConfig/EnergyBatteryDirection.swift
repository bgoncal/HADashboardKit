import Foundation

/// A direction a battery's electricity is measured in (`BATTERY_DIRECTIONS`), by the key of its
/// words.
public enum EnergyBatteryDirection: String, CaseIterable, Sendable {
    case fromGrid = "from_grid"
    case fromSolar = "from_solar"
    case toHome = "to_home"
    case toGrid = "to_grid"

    /// The field of the battery that holds the direction's energy statistic.
    public var energyKey: String {
        "stat_energy_\(rawValue)"
    }

    /// The field of the battery's `power_config` that holds the direction's power sensor.
    public var powerKey: String {
        "stat_rate_\(rawValue)"
    }

    public var isCharge: Bool {
        self == .fromGrid || self == .fromSolar
    }
}
