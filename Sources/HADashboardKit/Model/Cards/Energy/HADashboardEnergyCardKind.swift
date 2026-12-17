import Foundation

/// Which of the energy dashboard's cards a card is, by its `type`.
public enum HADashboardEnergyCardKind: String, Equatable, Sendable, CaseIterable {
    case energyCompare = "energy-compare"
    case energyDateSelection = "energy-date-selection"
    case energyDistribution = "energy-distribution"
    case energyUsageGraph = "energy-usage-graph"
    case energySolarGraph = "energy-solar-graph"
    case energyGasGraph = "energy-gas-graph"
    case energyWaterGraph = "energy-water-graph"
    case energyDevicesGraph = "energy-devices-graph"
    case energyDevicesDetailGraph = "energy-devices-detail-graph"
    case energySourcesTable = "energy-sources-table"
    case energySolarConsumedGauge = "energy-solar-consumed-gauge"
    case energySelfSufficiencyGauge = "energy-self-sufficiency-gauge"
    case energyGridNeutralityGauge = "energy-grid-neutrality-gauge"
    case energyGridBalance = "energy-grid-balance"
    case energyCarbonConsumedGauge = "energy-carbon-consumed-gauge"
    case energySankey = "energy-sankey"
    case powerSourcesGraph = "power-sources-graph"
    case powerSankey = "power-sankey"
    case waterSankey = "water-sankey"
    case waterFlowSankey = "water-flow-sankey"
    case gasSankey = "gas-sankey"
    case gasFlowSankey = "gas-flow-sankey"
    /// A value this version of the package does not know.
    case unknown
}
