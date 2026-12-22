import Foundation

/// The lists the energy configuration is made of (`EnergyPreferences`), by the key each is kept
/// and saved under.
public enum EnergyConfigSection: String, CaseIterable, Hashable, Sendable {
    case energySources = "energy_sources"
    case devices = "device_consumption"
    case waterDevices = "device_consumption_water"
    case gasDevices = "device_consumption_gas"
    case heatDevices = "device_consumption_heat"
    case fixedCosts = "fixed_costs"
}
