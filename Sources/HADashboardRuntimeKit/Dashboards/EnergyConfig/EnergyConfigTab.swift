import Foundation

/// The tabs of the energy configuration (`TABS` of `ha-config-energy`), by the last part of their
/// address: `/config/energy/electricity`.
public enum EnergyConfigTab: String, CaseIterable, Hashable, Sendable {
    case electricity
    case gas
    case water
    case heat
    /// A tab this package does not know. The frontend shows the electricity for it.
    case unknown

    /// The tabs the page offers, in the frontend's order.
    public static let offered: [EnergyConfigTab] = [.electricity, .gas, .water, .heat]

    /// What the tab's editor pages may edit (`EDITOR_KINDS`), in the frontend's order.
    public var editorKinds: [EnergyConfigEditorKind] {
        switch self {
        case .electricity: [.grid, .solar, .home, .battery, .device, .fixedCost]
        case .gas: [.gas, .device, .fixedCost]
        case .heat: [.heat, .device, .fixedCost]
        case .water: [.water, .device, .fixedCost]
        case .unknown: []
        }
    }

    /// The type the tab's fixed costs are kept under (`FIXED_COST_TYPES`): the electricity's are
    /// the grid's.
    public var fixedCostType: String? {
        switch self {
        case .electricity: "grid"
        case .gas: "gas"
        case .heat: "heat"
        case .water: "water"
        case .unknown: nil
        }
    }
}
