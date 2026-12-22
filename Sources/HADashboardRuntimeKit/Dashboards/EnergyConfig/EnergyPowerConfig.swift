import Foundation

/// The power measurement of a grid connection or a battery as its item keeps it: a `power_config`
/// of one or two sensors, or on items from before there was one, a bare `stat_rate`. The frontend's
/// `power-config.ts`.
public enum EnergyPowerConfig {
    public static let key = "power_config"
    /// The power statistic the server works out of the configuration, and the only one old items
    /// have.
    public static let legacyKey = "stat_rate"

    /// The sensors of an item's power measurement, by their field (`getInitialPowerConfig`).
    public static func sensors(of item: [String: HADashboardValue]) -> [String: String] {
        if let config = item[key]?.objectValue {
            return config.compactMapValues { value in
                if case let .string(id) = value, !id.isEmpty {
                    return id
                }
                return nil
            }
        }
        if let legacy = item[legacyKey]?.stringValue, !legacy.isEmpty {
            return ["stat_rate": legacy]
        }
        return [:]
    }

    /// How an item's power is measured (`getPowerTypeFromConfig`).
    public static func type(of item: [String: HADashboardValue]) -> EnergyPowerType {
        let sensors = sensors(of: item)
        if sensors["stat_rate_inverted"] != nil {
            return .inverted
        }
        if sensors["stat_rate_from"] != nil || sensors["stat_rate_to"] != nil {
            return .twoSensors
        }
        return sensors["stat_rate"] != nil ? .standard : .none
    }

    /// Whether every sensor a type needs is chosen (`isPowerConfigValid`).
    public static func isValid(_ type: EnergyPowerType, sensors: [String: String]) -> Bool {
        type.keys.allSatisfy { sensors[$0]?.isEmpty == false }
    }

    /// Writes a power measurement as the frontend's editors save it: the sensors of the type under
    /// `power_config`, and no `stat_rate`, which the server works out again; neither for no power
    /// measurement.
    public static func set(
        _ type: EnergyPowerType,
        sensors: [String: String],
        in item: inout [String: HADashboardValue]
    ) {
        item[legacyKey] = nil
        guard type != .none else {
            item[key] = nil
            return
        }
        var config: [String: HADashboardValue] = [:]
        for name in type.keys {
            if let sensor = sensors[name], !sensor.isEmpty {
                config[name] = .string(sensor)
            }
        }
        item[key] = .object(config)
    }

    /// The fields of a battery that is measured by direction, which has no single power
    /// measurement.
    public static let directionKeys = [
        "stat_energy_from_grid", "stat_energy_from_solar", "stat_energy_to_home", "stat_energy_to_grid",
    ]

    /// `isBatteryDirections`.
    public static func isMeasuredByDirection(_ item: [String: HADashboardValue]) -> Bool {
        directionKeys.contains { item[$0]?.stringValue?.isEmpty == false }
    }
}
