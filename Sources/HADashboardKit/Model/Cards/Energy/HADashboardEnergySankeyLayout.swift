import Foundation

/// What `layout` of `_EnergyCards` can be.
public enum HADashboardEnergySankeyLayout: String, Equatable, Sendable, CaseIterable {
    case auto
    case vertical
    case horizontal
    /// A value this version of the package does not know.
    case unknown
}
