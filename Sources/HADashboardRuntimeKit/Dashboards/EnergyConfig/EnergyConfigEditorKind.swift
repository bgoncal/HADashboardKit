import Foundation

/// What an editor page of the energy configuration edits, by the part of its address after the
/// tab: `/config/energy/electricity/grid/<key>`.
public enum EnergyConfigEditorKind: String, CaseIterable, Hashable, Sendable {
    case grid
    case solar
    case home
    case battery
    case device
    case fixedCost = "fixed_cost"
    case gas
    case heat
    case water
    case unknown
}
