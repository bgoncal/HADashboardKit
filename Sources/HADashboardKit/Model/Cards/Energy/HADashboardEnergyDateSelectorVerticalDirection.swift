import Foundation

/// What `vertical_opening_direction` of `_EnergyCards` can be.
public enum HADashboardEnergyDateSelectorVerticalDirection: String, Equatable, Sendable, CaseIterable {
    case auto
    case up
    case down
    /// A value this version of the package does not know.
    case unknown
}
