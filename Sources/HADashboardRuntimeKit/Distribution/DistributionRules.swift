import Foundation
import HAKit

/// The frontend's rules for a `distribution` card: which entities can share its bar, and what
/// each one adds to it.
public enum DistributionRules {
    /// What keeps a card's entities from sharing a bar: the frontend's `_validateDeviceClasses`.
    public enum Mismatch: Equatable, Sendable {
        /// They are of several domains, named in the order they first come.
        case domains([String])
        /// They are of several device classes, `none` for one with none.
        case deviceClasses([String])
    }

    /// Why the entities found cannot share a bar, or `nil` when they can. An entity not found is
    /// not counted.
    public static func mismatch(of entityIds: [String], entity: (String) -> HAEntity?) -> Mismatch? {
        var domains: [String] = []
        var deviceClasses: [String] = []
        for entityId in entityIds {
            guard let found = entity(entityId) else {
                continue
            }
            let domain = DashboardEntityState.domain(of: entityId)
            if !domains.contains(domain) {
                domains.append(domain)
            }
            let deviceClass = found.attributes.dictionary["device_class"] as? String ?? "none"
            if !deviceClasses.contains(deviceClass) {
                deviceClasses.append(deviceClass)
            }
        }
        if domains.count > 1 {
            return .domains(domains)
        }
        if deviceClasses.count > 1 {
            return .deviceClasses(deviceClasses)
        }
        return nil
    }

    /// What an entity's reading adds to the bar, in the unit without its prefix, so that a
    /// kilowatt is a thousand watts beside a meter that reads in watts. `nil` for nothing: a
    /// reading that is not a number, or not more than zero.
    public static func value(of entity: HAEntity) -> Double? {
        guard let reading = Double(entity.state), reading > 0 else {
            return nil
        }
        return normalized(reading, unit: entity.attributes.dictionary["unit_of_measurement"] as? String)
    }

    /// `normalizeValueBySIPrefix`: a unit longer than one letter that starts with an SI prefix
    /// (`T`, `G`, `M`, `k`, `m`, `µ`) is counted without it. A lone `m` is metres, not milli.
    public static func normalized(_ value: Double, unit: String?) -> Double {
        guard let unit, unit.count > 1, let prefix = unit.first, let multiplier = prefixMultipliers[prefix] else {
            return value
        }
        return value * multiplier
    }

    private static let prefixMultipliers: [Character: Double] = [
        "T": 1e12, "G": 1e9, "M": 1e6, "k": 1e3, "m": 1e-3, "\u{00B5}": 1e-6, "\u{03BC}": 1e-6,
    ]
}
