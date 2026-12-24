import Foundation
import HAKit

/// Reads the live meters of the energy dashboard in one unit, as the frontend's `getPowerFromState` and
/// `getFlowRateFromState` do.
public enum EnergyLiveReading {
    private static let litresPerGallon = 3.785411784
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

    private static func number(_ entity: HAEntity?) -> (value: Double, unit: String?)? {
        guard let entity, let value = Double(entity.state), value.isFinite else {
            return nil
        }
        return (value, entity.attributes.dictionary["unit_of_measurement"] as? String)
    }
}
