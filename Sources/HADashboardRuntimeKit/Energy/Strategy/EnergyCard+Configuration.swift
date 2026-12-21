import Foundation

public extension EnergyCard {
    /// The card a dashboard's configuration places, as the energy dashboard would draw it: its
    /// `combine_sources`, `types`, `show_only_totals`, `group_by_floor`/`group_by_area` and
    /// `show_legend`. `nil` for the date selection, which is not a card of the collection's data,
    /// and for a kind this build does not know.
    init?(configuration card: HADashboardEnergyCard) {
        let options = card.options
        let grouped = options.groupsByFloor != false || options.groupsByArea != false
        switch card.kind {
        case .energyCompare: self = .compare
        case .energyDistribution: self = .distribution
        case .energyGridBalance: self = .gridBalance
        case .energySolarConsumedGauge: self = .gauge(.solarConsumed)
        case .energySelfSufficiencyGauge: self = .gauge(.selfSufficiency)
        case .energyGridNeutralityGauge: self = .gauge(.gridNeutrality)
        case .energyCarbonConsumedGauge: self = .gauge(.carbonConsumed)
        case .energySourcesTable:
            self = .sourcesTable(
                types: options.types.map { $0.map { EnergySourceKind(rawValue: $0) ?? .unknown } },
                onlyTotals: options.showsOnlyTotals == true,
                combine: options.combinesSources
            )
        case .energyUsageGraph: self = .usageGraph(combine: options.combinesSources)
        case .energySolarGraph: self = .solarGraph(combine: options.combinesSources)
        case .energyGasGraph: self = .gasGraph(combine: options.combinesSources)
        case .energyWaterGraph: self = .waterGraph(combine: options.combinesSources)
        case .energyDevicesGraph: self = .devicesGraph
        case .energyDevicesDetailGraph: self = .devicesDetailGraph
        case .energySankey: self = .energySankey(groupByFloorAndArea: grouped)
        case .gasSankey: self = .gasSankey(groupByFloorAndArea: grouped)
        case .waterSankey: self = .waterSankey(groupByFloorAndArea: grouped)
        case .powerSankey: self = .powerSankey(groupByFloorAndArea: grouped)
        case .waterFlowSankey: self = .waterFlowSankey(groupByFloorAndArea: grouped)
        case .gasFlowSankey: self = .gasFlowSankey(groupByFloorAndArea: grouped)
        case .powerSourcesGraph:
            self = .powerSourcesGraph(combine: options.combinesSources, showsLegend: options.showsLegend != false)
        case .energyDateSelection, .unknown:
            return nil
        }
    }

    /// The energy collection a card follows when its configuration names none: the frontend's
    /// `DEFAULT_ENERGY_COLLECTION_KEY`.
    static let defaultCollectionKey = "energy_dashboard"
}
