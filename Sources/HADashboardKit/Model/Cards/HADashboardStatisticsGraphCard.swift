import Foundation

/// The `statistics-graph` card: long-term statistics of entities, as lines or bars.
/// `StatisticsGraphCardConfig` in the frontend.
public struct HADashboardStatisticsGraphCard: Equatable, Sendable {
    /// Which energy period selection the card follows, on a dashboard with several.
    public let collectionKey: String?
    public let title: String?
    public let entities: [HADashboardGraphEntity]
    public let unit: String?
    public let daysToShow: Double?
    public let period: HADashboardStatisticsGraphPeriod?
    public let statTypes: [HADashboardStatisticType]?
    public let chartType: HADashboardStatisticsChartType?
    public let minYAxis: Double?
    public let maxYAxis: Double?
    public let fitsYData: Bool?
    public let hidesLegend: Bool?
    public let usesLogarithmicScale: Bool?
    public let usesEnergyDateSelection: Bool?
    public let expandsLegend: Bool?

    public init(value: HADashboardValue) {
        self.collectionKey = value["collection_key"]?.stringValue
        self.title = value["title"]?.stringValue
        self.entities = HADashboardGraphEntity.list(from: value["entities"])
        self.unit = value["unit"]?.stringValue
        self.daysToShow = value["days_to_show"]?.doubleValue
        self.period = value.word("period", unknown: .unknown)
        self.statTypes = value.words("stat_types", unknown: .unknown)
        self.chartType = value.word("chart_type", unknown: .unknown)
        self.minYAxis = value["min_y_axis"]?.doubleValue
        self.maxYAxis = value["max_y_axis"]?.doubleValue
        self.fitsYData = value["fit_y_data"]?.boolValue
        self.hidesLegend = value["hide_legend"]?.boolValue
        self.usesLogarithmicScale = value["logarithmic_scale"]?.boolValue
        self.usesEnergyDateSelection = value["energy_date_selection"]?.boolValue
        self.expandsLegend = value["expand_legend"]?.boolValue
    }
}
