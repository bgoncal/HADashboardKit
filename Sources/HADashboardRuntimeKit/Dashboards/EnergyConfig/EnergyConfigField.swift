import Foundation

/// A field of an energy editor: the key of the item it fills, what it takes, whether the item
/// cannot be saved without it, and the keys of its words under `ui.panel.config.energy`.
public struct EnergyConfigField: Equatable, Sendable, Identifiable {
    public let key: String
    public let kind: EnergyConfigFieldKind
    public let isRequired: Bool
    /// The key of the field's label.
    public let label: String
    /// The key of what is said under the field, which may hold `{unit}`.
    public let helper: String?

    public var id: String {
        key
    }

    public init(
        _ key: String,
        _ kind: EnergyConfigFieldKind,
        isRequired: Bool = false,
        label: String,
        helper: String? = nil
    ) {
        self.key = key
        self.kind = kind
        self.isRequired = isRequired
        self.label = label
        self.helper = helper
    }

    private static let energy = EnergyConfigFieldKind.statistic(unitClasses: ["energy"], deviceClasses: [])
    private static let power = EnergyConfigFieldKind.statistic(unitClasses: ["power"], deviceClasses: [])
    private static let flowRate = EnergyConfigFieldKind.statistic(
        unitClasses: ["volume_flow_rate"],
        deviceClasses: []
    )
    private static let priceDomains = ["sensor", "input_number"]

    /// The fields of a group's editor, in the frontend's order. A battery's totals and its single
    /// power measurement only show while it is measured in total. What the frontend's editors
    /// offer beyond these (an energy sensor derived from a power one, the meter suggestions) is
    /// not offered.
    // One arm an editor.
    // swiftlint:disable:next function_body_length
    static func fields(of group: EnergyConfigGroup) -> [EnergyConfigField] {
        switch group.kind {
        case .grid:
            [
                EnergyConfigField(
                    "stat_energy_from", energy,
                    label: "grid.dialog.energy_from_grid", helper: "grid.dialog.energy_from_helper"
                ),
                EnergyConfigField(
                    "stat_energy_to", energy,
                    label: "grid.dialog.energy_to_grid", helper: "grid.dialog.energy_to_helper"
                ),
                EnergyConfigField("name", .name, label: "grid.dialog.display_name"),
                EnergyConfigField(
                    EnergyPowerConfig.key, .power(words: "grid.dialog"),
                    label: "grid.dialog.sensor_type", helper: "grid.dialog.sensor_type_para"
                ),
                EnergyConfigField(
                    "stat_cost", .cost(.costs),
                    label: "grid.dialog.import_cost", helper: "grid.dialog.import_cost_para"
                ),
                EnergyConfigField(
                    "stat_compensation", .cost(.compensation),
                    label: "grid.dialog.export_compensation", helper: "grid.dialog.export_compensation_para"
                ),
            ]
        case .solar:
            [
                EnergyConfigField(
                    "stat_energy_from", energy, isRequired: true,
                    label: "solar.dialog.solar_production_energy", helper: "solar.dialog.entity_para"
                ),
                EnergyConfigField("name", .name, label: "solar.dialog.display_name"),
                EnergyConfigField(
                    "stat_rate", power,
                    label: "solar.dialog.solar_production_power", helper: "solar.dialog.entity_para"
                ),
                EnergyConfigField(
                    "config_entry_solar_forecast", .solarForecast,
                    label: "solar.dialog.solar_production_forecast",
                    helper: "solar.dialog.solar_production_forecast_description"
                ),
            ]
        case .home:
            [
                EnergyConfigField(
                    "stat_energy_to", energy, isRequired: true,
                    label: "home.dialog.home_energy", helper: "home.dialog.entity_para"
                ),
                EnergyConfigField("name", .name, label: "home.dialog.display_name"),
                EnergyConfigField(
                    "stat_rate", power, label: "home.dialog.home_power", helper: "home.dialog.entity_para"
                ),
            ]
        case .battery:
            [
                EnergyConfigField(
                    "measurement", .batteryMeasurement,
                    label: "battery.dialog.measurement", helper: "battery.dialog.measurement_intro"
                ),
                EnergyConfigField(
                    "stat_energy_to", energy, isRequired: true, label: "battery.dialog.energy_into_battery"
                ),
                EnergyConfigField(
                    "stat_energy_from", energy, isRequired: true, label: "battery.dialog.energy_out_of_battery"
                ),
                EnergyConfigField("name", .name, label: "battery.dialog.display_name"),
                EnergyConfigField(
                    EnergyPowerConfig.key, .power(words: "battery.dialog"),
                    label: "battery.dialog.sensor_type", helper: "battery.dialog.sensor_type_para"
                ),
                EnergyConfigField(
                    "stat_soc", .entity(domains: ["sensor"], deviceClass: "battery"),
                    label: "battery.dialog.state_of_charge", helper: "battery.dialog.state_of_charge_helper"
                ),
                EnergyConfigField(
                    "capacity", .capacity, label: "battery.dialog.capacity", helper: "battery.dialog.capacity_helper"
                ),
            ]
        case .gas:
            [
                EnergyConfigField(
                    "stat_energy_from", .statistic(unitClasses: ["volume", "energy"], deviceClasses: ["gas", "energy"]),
                    isRequired: true, label: "gas.dialog.gas_usage", helper: "gas.dialog.entity_para"
                ),
                EnergyConfigField("name", .name, label: "gas.dialog.display_name"),
                EnergyConfigField(
                    "stat_rate", flowRate, label: "gas.dialog.gas_flow_rate", helper: "gas.dialog.flow_rate_para"
                ),
                EnergyConfigField("stat_cost", .cost(.costs), label: "gas.dialog.cost_tracking"),
            ]
        case .water:
            [
                EnergyConfigField(
                    "stat_energy_from", .statistic(unitClasses: ["volume"], deviceClasses: ["water"]),
                    isRequired: true, label: "water.dialog.water_usage", helper: "water.dialog.entity_para"
                ),
                EnergyConfigField("name", .name, label: "water.dialog.display_name"),
                EnergyConfigField(
                    "stat_rate", flowRate, label: "water.dialog.water_flow_rate", helper: "water.dialog.flow_rate_para"
                ),
                EnergyConfigField("stat_cost", .cost(.costs), label: "water.dialog.cost_tracking"),
            ]
        case .heat:
            [
                EnergyConfigField(
                    "stat_energy_from", .statistic(unitClasses: ["energy"], deviceClasses: ["energy"]),
                    isRequired: true, label: "heat.dialog.heat_usage", helper: "heat.dialog.entity_para"
                ),
                EnergyConfigField("name", .name, label: "heat.dialog.display_name"),
                EnergyConfigField("stat_rate", power, label: "heat.dialog.heat_power"),
                EnergyConfigField("stat_cost", .cost(.costs), label: "heat.dialog.cost_tracking"),
            ]
        case .device:
            deviceFields(of: group.tab)
        case .fixedCost:
            [
                EnergyConfigField("name", .name, isRequired: true, label: "fixed_costs.dialog.name"),
                EnergyConfigField(
                    "number_amount", .cost(.fixedAmount), isRequired: true, label: "fixed_costs.dialog.amount_type"
                ),
                EnergyConfigField(
                    "period", .period, isRequired: true,
                    label: "fixed_costs.dialog.period", helper: "fixed_costs.dialog.period_helper"
                ),
            ]
        case .unknown:
            []
        }
    }

    private static func deviceFields(of tab: EnergyConfigTab) -> [EnergyConfigField] {
        let words: String
        let consumption: (label: String, kind: EnergyConfigFieldKind)
        let rate: (label: String, kind: EnergyConfigFieldKind)
        switch tab {
        case .gas:
            words = "device_consumption_gas"
            consumption = (
                "device_consumption_gas",
                .statistic(unitClasses: ["volume", "energy"], deviceClasses: ["gas", "energy"])
            )
            rate = ("device_consumption_gas_flow_rate", flowRate)
        case .water:
            words = "device_consumption_water"
            consumption = ("device_consumption_water", .statistic(unitClasses: ["volume"], deviceClasses: ["water"]))
            rate = ("device_consumption_water_flow_rate", flowRate)
        case .heat:
            words = "device_consumption_heat"
            consumption = ("device_consumption_energy", .statistic(unitClasses: ["energy"], deviceClasses: ["energy"]))
            rate = ("device_consumption_power", power)
        case .electricity, .unknown:
            words = "device_consumption"
            consumption = ("device_consumption_energy", energy)
            rate = ("device_consumption_power", power)
        }
        return [
            EnergyConfigField(
                "stat_consumption", consumption.kind, isRequired: true,
                label: "\(words).dialog.\(consumption.label)", helper: "\(words).dialog.selected_stat_intro"
            ),
            EnergyConfigField("name", .name, label: "\(words).dialog.display_name"),
            EnergyConfigField("stat_rate", rate.kind, label: "\(words).dialog.\(rate.label)"),
            EnergyConfigField(
                "included_in_stat", .upstreamDevice,
                label: "\(words).dialog.included_in_device", helper: "\(words).dialog.included_in_device_helper"
            ),
        ]
    }
}
