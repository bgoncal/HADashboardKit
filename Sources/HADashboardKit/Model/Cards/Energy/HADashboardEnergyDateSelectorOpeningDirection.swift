import Foundation

/// What `opening_direction` of `_EnergyCards` can be.
public enum HADashboardEnergyDateSelectorOpeningDirection: String, Equatable, Sendable, CaseIterable {
    case auto
    case right
    case left
    case center
    case inline
    /// A value this version of the package does not know.
    case unknown
}
