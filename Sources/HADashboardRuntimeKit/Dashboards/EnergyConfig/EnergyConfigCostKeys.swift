import Foundation

/// The three fields a source keeps its costs in, of which at most one is set: the import costs of
/// a grid connection, its export compensation, the costs of gas, water or heat, the amount of a
/// fixed cost.
public struct EnergyConfigCostKeys: Equatable, Sendable {
    /// The statistic of the total; `nil` where there is none to choose (a fixed cost).
    public let statistic: String?
    public let entity: String
    public let number: String

    public init(statistic: String?, entity: String, number: String) {
        self.statistic = statistic
        self.entity = entity
        self.number = number
    }

    public static let costs = EnergyConfigCostKeys(
        statistic: "stat_cost",
        entity: "entity_energy_price",
        number: "number_energy_price"
    )
    public static let compensation = EnergyConfigCostKeys(
        statistic: "stat_compensation",
        entity: "entity_energy_price_export",
        number: "number_energy_price_export"
    )
    public static let fixedAmount = EnergyConfigCostKeys(
        statistic: nil,
        entity: "entity_amount",
        number: "number_amount"
    )

    /// The choices offered, in the frontend's order.
    public var choices: [EnergyConfigCostChoice] {
        statistic == nil ? [.number, .entity] : [.none, .statistic, .entity, .number]
    }

    /// The choice an item is on: whichever of its fields is set.
    public func choice(of item: [String: HADashboardValue]) -> EnergyConfigCostChoice {
        if let statistic, item[statistic]?.stringValue?.isEmpty == false {
            return .statistic
        }
        if item[entity]?.stringValue?.isEmpty == false {
            return .entity
        }
        if item[number]?.doubleValue != nil {
            return .number
        }
        return statistic == nil ? .number : .none
    }

    /// Sets one of the fields, the others going back to `null` as the frontend's editors put
    /// them.
    public func set(
        _ choice: EnergyConfigCostChoice,
        value: HADashboardValue?,
        in item: inout [String: HADashboardValue]
    ) {
        if let statistic {
            item[statistic] = choice == .statistic ? value ?? .null : .null
        }
        item[entity] = choice == .entity ? value ?? .null : .null
        item[number] = choice == .number ? value ?? .null : .null
    }
}
