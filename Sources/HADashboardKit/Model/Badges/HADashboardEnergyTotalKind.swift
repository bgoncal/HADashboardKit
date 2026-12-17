import Foundation

/// Which total an energy badge shows, by its `type`.
public enum HADashboardEnergyTotalKind: String, Equatable, Sendable, CaseIterable {
    case power = "power-total"
    case water = "water-total"
    case gas = "gas-total"
    case unknown
}
