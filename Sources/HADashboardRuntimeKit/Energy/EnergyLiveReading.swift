import Foundation
import HAKit

/// Reads the live meters of the energy dashboard in one unit, as the frontend's `getPowerFromState` and
/// `getFlowRateFromState` do.
public enum EnergyLiveReading {
    public static let litresPerGallon = 3.785411784
    /// `FLOW_RATE_TO_LMIN`.
    private static let litresPerMinute: [String: Double] = [
        "m³/h": 1000.0 / 60,
        "m³/min": 1000,
        "m³/s": 60000,
        "ft³/min": 28.316846592,
        "L/h": 1.0 / 60,
        "L/min": 1,
        "L/s": 60,
        "gal/h": litresPerGallon / 60,
        "gal/min": litresPerGallon,
        "gal/d": litresPerGallon / 1440,
        "mL/s": 0.06,
    ]

    /// `nil` for an entity that is not there or has no number.
    public static func watts(_ entity: HAEntity?) -> Double? {
        number(entity).map { DistributionRules.normalized($0.value, unit: $0.unit) }
    }

    /// Litres a minute, or the number as it is for a unit that is not known.
    public static func flow(_ entity: HAEntity?) -> Double? {
        number(entity).map { reading in
            reading.value * (reading.unit.flatMap { litresPerMinute[$0] } ?? 1)
        }
    }

    /// What the home draws now, in watts: what its own live meter reads, or what comes from the grid, the
    /// sun and the batteries less what goes back to them. Never less than nothing.
    public static func homePower(
        _ preferences: EnergyDashboardPreferences,
        entity: (_ entityId: String) -> HAEntity?
    ) -> Double {
        if let meter = preferences.homeSources.lazy.compactMap(\.rateStatistic).first,
           let home = watts(entity(meter)) {
            return max(home, 0)
        }
        func readings(_ meters: [String?]) -> [Double] {
            meters.compactMap { $0.flatMap { watts(entity($0)) } }
        }
        let solar = readings(preferences.solarSources.map(\.rateStatistic)).reduce(0) { $0 + max($1, 0) }
        let others = readings(
            preferences.gridSources.map(\.rateStatistic) + preferences.batterySources.map(\.rateStatistic)
        )
        return max(others.reduce(solar, +), 0)
    }

    /// What flows through the meters of a kind of source now, in the unit of the first of them that reads
    /// something (the frontend's `computeTotalFlowRate`). `nil` where none does.
    ///
    /// - Parameter kind: `.water` or `.gas`.
    public static func totalFlow(
        _ kind: EnergySourceKind,
        _ preferences: EnergyDashboardPreferences,
        entity: (_ entityId: String) -> HAEntity?
    ) -> (value: Double, unit: String)? {
        var total: (value: Double, unit: String)?
        for source in preferences.resourceSources(kind) {
            guard let reading = number(source.rateStatistic.flatMap(entity)), let unit = reading.unit else {
                continue
            }
            let value = max(reading.value, 0)
            guard let sum = total else {
                total = (value, unit)
                continue
            }
            if unit != sum.unit, let factor = litresPerMinute[unit], let target = litresPerMinute[sum.unit] {
                total = (sum.value + value * factor / target, sum.unit)
            } else {
                total = (sum.value + value, sum.unit)
            }
        }
        return total
    }

    private static func number(_ entity: HAEntity?) -> (value: Double, unit: String?)? {
        guard let entity, let value = Double(entity.state), value.isFinite else {
            return nil
        }
        return (value, entity.attributes.dictionary["unit_of_measurement"] as? String)
    }
}
