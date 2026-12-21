import Foundation

/// The `statistic` card: one figure of an entity's long-term statistics over a period.
/// `StatisticCardConfig` in the frontend.
public struct HADashboardStatisticCard: Equatable, Sendable {
    /// Which energy period selection the card follows, on a dashboard with several.
    public let collectionKey: String?
    /// The entity, or the external statistic (`domain:name`), whose figure is shown.
    public let entity: String
    public let name: HADashboardEntityContent?
    public let icon: String?
    /// Written after the figure in place of the statistic's own unit.
    public let unit: String?
    public let entities: [HADashboardEntityConfig]
    public let period: HADashboardStatisticCardPeriod?
    public let usesEnergyDateSelection: Bool?
    public let statType: HADashboardStatisticType?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?

    public init(value: HADashboardValue) {
        self.collectionKey = value["collection_key"]?.stringValue
        self.entity = value["entity"]?.stringValue ?? ""
        self.icon = value["icon"]?.stringValue
        self.unit = value["unit"]?.stringValue
        self.name = HADashboardEntityContent(name: value["name"])
        self.entities = HADashboardEntityConfig.list(from: value["entities"])
        self.period = HADashboardStatisticCardPeriod(value: value["period"])
        self.usesEnergyDateSelection = value["energy_date_selection"]?.boolValue
        self.statType = value.word("stat_type", unknown: .unknown)
        self.theme = value["theme"]?.stringValue
    }
}
