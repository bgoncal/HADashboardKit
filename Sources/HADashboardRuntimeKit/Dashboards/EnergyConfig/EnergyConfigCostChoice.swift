import Foundation

/// How the costs of a source are kept track of (`CostType` of the frontend's source editors), by
/// the value of the choice.
public enum EnergyConfigCostChoice: String, CaseIterable, Sendable {
    case none = "no-costs"
    /// An entity that tracks the total costs.
    case statistic
    /// An entity with the current price.
    case entity
    /// A price that does not change.
    case number
}
