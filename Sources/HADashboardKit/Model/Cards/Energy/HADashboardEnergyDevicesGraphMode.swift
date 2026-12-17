import Foundation

/// What `modes` of `_EnergyCards` can be.
public enum HADashboardEnergyDevicesGraphMode: String, Equatable, Sendable, CaseIterable {
    case bar
    case pie
    /// A value this version of the package does not know.
    case unknown
}
