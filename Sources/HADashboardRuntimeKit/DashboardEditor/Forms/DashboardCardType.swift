/// The cards the frontend has: the `type` of a card's configuration.
public enum DashboardCardType: String, CaseIterable, Sendable {
    case alarmPanel = "alarm-panel"
    case alert
    case area
    case button
    case calendar
    case clock
    case conditional
    case date
    case discoveredDevices = "discovered-devices"
    case distribution
    case emptyState = "empty-state"
    case entities
    case entity
    case entityButton = "entity-button"
    case entityFilter = "entity-filter"
    case error
    case gauge
    case glance
    case grid
    case heading
    case historyGraph = "history-graph"
    case homeSummary = "home-summary"
    case horizontalStack = "horizontal-stack"
    case humidifier
    case iframe
    case light
    case logbook
    case map
    case markdown
    case mediaControl = "media-control"
    case picture
    case pictureElements = "picture-elements"
    case pictureEntity = "picture-entity"
    case pictureGlance = "picture-glance"
    case plantStatus = "plant-status"
    case recoveryMode = "recovery-mode"
    case repairs
    case sensor
    case shoppingList = "shopping-list"
    case shortcut
    case starting
    case statistic
    case statisticsGraph = "statistics-graph"
    case thermostat
    case tile
    case timerList = "timer-list"
    case todoList = "todo-list"
    case toggleGroup = "toggle-group"
    case updates
    case verticalStack = "vertical-stack"
    case weatherForecast = "weather-forecast"

    case energyCarbonGauge = "energy-carbon-consumed-gauge"
    case energyCompare = "energy-compare"
    case energyDateSelection = "energy-date-selection"
    case energyDevicesDetailGraph = "energy-devices-detail-graph"
    case energyDevicesGraph = "energy-devices-graph"
    case energyDistribution = "energy-distribution"
    case energyGasGraph = "energy-gas-graph"
    case energyGridBalance = "energy-grid-balance"
    case energyGridNeutralityGauge = "energy-grid-neutrality-gauge"
    case energyHeatGraph = "energy-heat-graph"
    case energyResourceFlowSankey = "energy-resource-flow-sankey"
    case energyResourceGraph = "energy-resource-graph"
    case energyResourceSankey = "energy-resource-sankey"
    case energySankey = "energy-sankey"
    case energySelfSufficiencyGauge = "energy-self-sufficiency-gauge"
    case energySolarConsumedGauge = "energy-solar-consumed-gauge"
    case energySolarGraph = "energy-solar-graph"
    case energySourcesTable = "energy-sources-table"
    case energyUsageGraph = "energy-usage-graph"
    case energyWaterGraph = "energy-water-graph"
    case gasDevicesDetailGraph = "gas-devices-detail-graph"
    case gasDevicesGraph = "gas-devices-graph"
    case gasFlowSankey = "gas-flow-sankey"
    case gasSankey = "gas-sankey"
    case heatDevicesDetailGraph = "heat-devices-detail-graph"
    case heatDevicesGraph = "heat-devices-graph"
    case heatSankey = "heat-sankey"
    case powerSankey = "power-sankey"
    case powerSourcesGraph = "power-sources-graph"
    case waterDevicesDetailGraph = "water-devices-detail-graph"
    case waterDevicesGraph = "water-devices-graph"
    case waterFlowSankey = "water-flow-sankey"
    case waterSankey = "water-sankey"

    /// A card of a custom element, or one the frontend got since.
    case unknown

    /// - Parameter type: The `type` of a card's configuration.
    public init(type: String?) {
        self = type.flatMap(DashboardCardType.init(rawValue:)) ?? .unknown
    }

    /// Whether the card draws the energy dashboard's numbers, chosen by the date of a collection.
    public var isAboutEnergy: Bool {
        rawValue.hasPrefix("energy-")
            || ["gas-", "heat-", "power-", "water-"].contains(where: rawValue.hasPrefix)
    }
}
