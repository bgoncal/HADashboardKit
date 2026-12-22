import Foundation

/// What a field of an energy editor takes.
public enum EnergyConfigFieldKind: Equatable, Sendable {
    /// A long-term statistic of some unit classes (`ha-statistic-picker`'s `includeUnitClass`),
    /// of entities of some device classes when any are named (`includeDeviceClass`).
    case statistic(unitClasses: [String], deviceClasses: [String])
    /// The item's display name, which the statistic's own name stands in for.
    case name
    /// An entity of some domains, of a device class when one is named.
    case entity(domains: [String], deviceClass: String?)
    /// A number, with the unit it is in.
    case number(unit: String?)
    /// How power is measured: a choice of one sensor, one with its signs inverted or two, and the
    /// sensors the choice needs. `words` is where the field's words are: `grid.dialog`.
    case power(words: String)
    /// What a battery measures: in total, or by direction, with the statistics and power sensors
    /// of each direction.
    case batteryMeasurement
    /// A battery's capacity: typed, or read from a sensor.
    case capacity
    /// How costs are tracked: a choice, and the field the choice needs.
    case cost(EnergyConfigCostKeys)
    /// Another device of the same list this one is already counted by (`included_in_stat`).
    case upstreamDevice
    /// How often a fixed cost is charged.
    case period
    /// The solar forecasts to show, among the entries of the integrations that make them.
    case solarForecast
}
