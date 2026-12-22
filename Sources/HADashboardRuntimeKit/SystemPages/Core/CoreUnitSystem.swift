import Foundation

/// The unit system a home is set to (`unit_system` of `config/core/update`).
public enum CoreUnitSystem: String, CaseIterable, Sendable {
    case metric
    case usCustomary = "us_customary"
    case unknown
}
