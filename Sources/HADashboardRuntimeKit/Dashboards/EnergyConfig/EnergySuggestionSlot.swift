import Foundation

/// Where a meter that is not in the energy dashboard yet can be added
/// (`EnergySuggestionSlot` of `energy_suggestions.ts`), by the key its words are kept under.
public enum EnergySuggestionSlot: String, CaseIterable, Hashable, Sendable {
    case gridImport = "grid_import"
    case gridExport = "grid_export"
    case solar
    case batteryCharge = "battery_charge"
    case batteryDischarge = "battery_discharge"
    case home
    case device
    case gas
    case gasDevice = "device_gas"
    case water
    case waterDevice = "device_water"

    /// The card whose editor adds the meter.
    public var group: EnergyConfigGroup {
        switch self {
        case .gridImport, .gridExport: EnergyConfigGroup(tab: .electricity, kind: .grid)
        case .solar: EnergyConfigGroup(tab: .electricity, kind: .solar)
        case .batteryCharge, .batteryDischarge: EnergyConfigGroup(tab: .electricity, kind: .battery)
        case .home: EnergyConfigGroup(tab: .electricity, kind: .home)
        case .device: EnergyConfigGroup(tab: .electricity, kind: .device)
        case .gas: EnergyConfigGroup(tab: .gas, kind: .gas)
        case .gasDevice: EnergyConfigGroup(tab: .gas, kind: .device)
        case .water: EnergyConfigGroup(tab: .water, kind: .water)
        case .waterDevice: EnergyConfigGroup(tab: .water, kind: .device)
        }
    }

    /// The field of the new item the meter is filled into.
    public var field: String {
        switch self {
        case .gridImport, .solar, .batteryDischarge, .gas, .water: "stat_energy_from"
        case .gridExport, .batteryCharge, .home: "stat_energy_to"
        case .device, .gasDevice, .waterDevice: "stat_consumption"
        }
    }

    /// What an electricity meter can be. The dashboard has one whole-home meter at most.
    static func electricity(hasHome: Bool) -> [EnergySuggestionSlot] {
        [.gridImport, .gridExport, .solar, .batteryCharge, .batteryDischarge] + (hasHome ? [] : [.home]) + [.device]
    }
}
