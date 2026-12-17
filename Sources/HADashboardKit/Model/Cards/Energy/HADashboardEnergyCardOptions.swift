import Foundation

/// What the energy dashboard's cards can be configured with, whichever of them it is.
public struct HADashboardEnergyCardOptions: Equatable, Sendable {
    /// Which energy period selection the card follows, on a dashboard with several.
    public let collectionKey: String?
    public let title: String?
    public let layout: HADashboardEnergySankeyLayout?
    public let groupsByFloor: Bool?
    public let groupsByArea: Bool?
    public let maxDevices: Int?
    public let showsValues: Bool?
    public let combinesSources: Bool?
    public let verticalOpeningDirection: HADashboardEnergyDateSelectorVerticalDirection?
    public let openingDirection: HADashboardEnergyDateSelectorOpeningDirection?
    public let disablesCompare: Bool?
    public let showsCombineSources: Bool?
    public let linksDashboard: Bool?
    public let showsLegend: Bool?
    public let expandsLegend: Bool?
    public let hidesCompoundStats: Bool?
    public let modes: [HADashboardEnergyDevicesGraphMode]?
    /// The kinds of source a sources table lists: `grid`, `solar`, `battery`, `gas`, `water`.
    public let types: [String]?
    public let showsOnlyTotals: Bool?

    public init(value: HADashboardValue) {
        self.collectionKey = value["collection_key"]?.stringValue
        self.title = value["title"]?.stringValue
        self.layout = value.word("layout", unknown: .unknown)
        self.groupsByFloor = value["group_by_floor"]?.boolValue
        self.groupsByArea = value["group_by_area"]?.boolValue
        self.maxDevices = value["max_devices"]?.intValue
        self.showsValues = value["show_values"]?.boolValue
        self.combinesSources = value["combine_sources"]?.boolValue
        self.verticalOpeningDirection = value.word("vertical_opening_direction", unknown: .unknown)
        self.openingDirection = value.word("opening_direction", unknown: .unknown)
        self.disablesCompare = value["disable_compare"]?.boolValue
        self.showsCombineSources = value["show_combine_sources"]?.boolValue
        self.linksDashboard = value["link_dashboard"]?.boolValue
        self.showsLegend = value["show_legend"]?.boolValue
        self.expandsLegend = value["expand_legend"]?.boolValue
        self.hidesCompoundStats = value["hide_compound_stats"]?.boolValue
        self.modes = value.words("modes", unknown: .unknown)
        self.types = value["types"]?.stringArrayValue
        self.showsOnlyTotals = value["show_only_totals"]?.boolValue
    }
}
