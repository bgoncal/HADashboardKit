import Foundation

/// How often a fixed cost is charged (`FixedCostPeriod`).
public enum EnergyFixedCostPeriod: String, CaseIterable, Sendable {
    case day
    case month
    case year
    case unknown

    public init(serverValue: String?) {
        self = serverValue.flatMap(Self.init(rawValue:)) ?? .unknown
    }

    /// The periods the editor offers.
    public static let offered: [EnergyFixedCostPeriod] = [.day, .month, .year]
}
