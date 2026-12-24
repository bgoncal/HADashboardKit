import Foundation

/// A long-term statistic an energy editor can pick (an entry of `recorder/list_statistic_ids`).
public struct EnergyStatisticChoice: Identifiable, Equatable, Sendable {
    /// `sensor.grid_import`, or `source:name` for one an integration imports.
    public let id: String
    /// The name the statistic was recorded with, which one without an entity is called by.
    public let name: String?
    public let unit: String?
    /// `energy`, `power`, `volume`…
    public let unitClass: String?
    /// Whether it adds up, as a meter does.
    public let hasSum: Bool

    public init(
        id: String,
        name: String? = nil,
        unit: String? = nil,
        unitClass: String? = nil,
        hasSum: Bool = false
    ) {
        self.id = id
        self.name = name
        self.unit = unit
        self.unitClass = unitClass
        self.hasSum = hasSum
    }

    public init?(value: HADashboardValue) {
        guard let id = value["statistic_id"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            name: value["name"]?.stringValue,
            unit: value["display_unit_of_measurement"]?.stringValue
                ?? value["statistics_unit_of_measurement"]?.stringValue,
            unitClass: value["unit_class"]?.stringValue,
            hasSum: value["has_sum"]?.boolValue ?? false
        )
    }

    public static func choices(_ value: HADashboardValue?) -> [EnergyStatisticChoice] {
        (value?.arrayValue ?? []).compactMap(EnergyStatisticChoice.init(value:))
    }

    /// The statistics a field offers (`ha-statistic-picker`): of one of its unit classes, not
    /// used elsewhere, and, for one that is an entity with a state, of one of its device classes.
    public static func offered(
        _ choices: [EnergyStatisticChoice],
        unitClasses: [String],
        deviceClasses: [String],
        excluding excluded: [String],
        deviceClassOf: (String) -> String??
    ) -> [EnergyStatisticChoice] {
        choices.filter { choice in
            guard !excluded.contains(choice.id) else {
                return false
            }
            guard unitClasses.isEmpty || choice.unitClass.map(unitClasses.contains) == true else {
                return false
            }
            guard !deviceClasses.isEmpty, let deviceClass = deviceClassOf(choice.id) else {
                // No state to read a device class from: the statistic is offered.
                return true
            }
            return deviceClass.map(deviceClasses.contains) ?? false
        }
    }
}
