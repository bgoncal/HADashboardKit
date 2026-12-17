import Foundation

/// One of the energy dashboard's cards: a graph, a gauge, a flow or the period selector they all
/// follow. The frontend's `EnergyCardConfig` and the configurations built on it.
public struct HADashboardEnergyCard: Equatable, Sendable {
    public let kind: HADashboardEnergyCardKind
    public let options: HADashboardEnergyCardOptions

    init?(type: String, value: HADashboardValue) {
        guard let kind = HADashboardEnergyCardKind(rawValue: type), kind != .unknown else {
            return nil
        }
        self.kind = kind
        self.options = HADashboardEnergyCardOptions(value: value)
    }
}
