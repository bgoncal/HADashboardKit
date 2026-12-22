import Foundation

/// A battery of the energy configuration as its editor changes it
/// (`ha-energy-battery-source-editor`'s `toSource`): measured in total or by direction, with its
/// capacity typed or read from a sensor. Only the fields of what is chosen are kept.
public enum EnergyBattery {
    /// How a battery is measured (`getBatteryMode`): by direction once any direction has a
    /// statistic.
    public static func mode(of item: [String: HADashboardValue]) -> EnergyBatteryMode {
        EnergyPowerConfig.isMeasuredByDirection(item) ? .directions : .total
    }

    /// Changes what a battery measures: the other way's statistics and power sensors go.
    public static func set(_ mode: EnergyBatteryMode, in item: inout [String: HADashboardValue]) {
        item[EnergyPowerConfig.key] = nil
        item[EnergyPowerConfig.legacyKey] = nil
        switch mode {
        case .total:
            for direction in EnergyBatteryDirection.allCases {
                item[direction.energyKey] = nil
            }
            item["stat_energy_from"] = item["stat_energy_from"] ?? ""
            item["stat_energy_to"] = item["stat_energy_to"] ?? ""
        case .directions:
            item["stat_energy_from"] = nil
            item["stat_energy_to"] = nil
        }
    }

    /// A direction's power sensor.
    public static func power(
        of direction: EnergyBatteryDirection,
        in item: [String: HADashboardValue]
    ) -> String? {
        item[EnergyPowerConfig.key]?[direction.powerKey]?.stringValue.flatMap { $0.isEmpty ? nil : $0 }
    }

    /// Sets a direction's energy statistic; an empty one is left out.
    public static func setEnergy(
        _ statistic: String?,
        of direction: EnergyBatteryDirection,
        in item: inout [String: HADashboardValue]
    ) {
        item[direction.energyKey] = statistic.flatMap { $0.isEmpty ? nil : HADashboardValue.string($0) }
    }

    /// Sets a direction's power sensor; without any, the battery has no `power_config`.
    public static func setPower(
        _ sensor: String?,
        of direction: EnergyBatteryDirection,
        in item: inout [String: HADashboardValue]
    ) {
        var config = item[EnergyPowerConfig.key]?.objectValue ?? [:]
        config[direction.powerKey] = sensor.flatMap { $0.isEmpty ? nil : HADashboardValue.string($0) }
        item[EnergyPowerConfig.key] = config.isEmpty ? nil : .object(config)
        item[EnergyPowerConfig.legacyKey] = nil
    }

    /// Whether a battery measured by direction can be saved: something charges it and something
    /// discharges it, and every direction with a power sensor has its energy statistic.
    public static func areDirectionsValid(_ item: [String: HADashboardValue]) -> Bool {
        let hasEnergy = { (direction: EnergyBatteryDirection) in
            item[direction.energyKey]?.stringValue?.isEmpty == false
        }
        let directions = EnergyBatteryDirection.allCases
        guard directions.contains(where: { $0.isCharge && hasEnergy($0) }),
              directions.contains(where: { !$0.isCharge && hasEnergy($0) }) else {
            return false
        }
        return directions.allSatisfy { power(of: $0, in: item) == nil || hasEnergy($0) }
    }

    /// Whether the capacity is read from a sensor (`CapacityType`).
    public static func usesCapacitySensor(_ item: [String: HADashboardValue]) -> Bool {
        item["entity_capacity"]?.stringValue?.isEmpty == false
    }

    /// Sets the capacity one way, the other going.
    public static func setCapacity(
        sensor: String?,
        manual: Double?,
        usesSensor: Bool,
        in item: inout [String: HADashboardValue]
    ) {
        item["entity_capacity"] = usesSensor ? sensor.flatMap { $0.isEmpty ? nil : .string($0) } : nil
        item["capacity"] = usesSensor ? nil : manual.map(HADashboardValue.number)
    }
}
