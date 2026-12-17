import Foundation

/// The `history-graph` card: what entities read over the last hours, as lines and bands.
/// `HistoryGraphCardConfig` in the frontend.
public struct HADashboardHistoryGraphCard: Equatable, Sendable {
    public let entities: [HADashboardGraphEntity]
    /// How far back the card looks.
    public let hoursToShow: Double?
    public let title: String?
    public let showsNames: Bool?
    public let labelPosition: HADashboardHistoryGraphCardLabelPosition?
    public let usesLogarithmicScale: Bool?
    public let minYAxis: Double?
    public let maxYAxis: Double?
    public let fitsYData: Bool?
    public let splitsDeviceClasses: Bool?
    public let expandsLegend: Bool?

    public init(value: HADashboardValue) {
        self.entities = HADashboardGraphEntity.list(from: value["entities"])
        self.hoursToShow = value["hours_to_show"]?.doubleValue
        self.title = value["title"]?.stringValue
        self.showsNames = value["show_names"]?.boolValue
        self.labelPosition = value.word("label_position", unknown: .unknown)
        self.usesLogarithmicScale = value["logarithmic_scale"]?.boolValue
        self.minYAxis = value["min_y_axis"]?.doubleValue
        self.maxYAxis = value["max_y_axis"]?.doubleValue
        self.fitsYData = value["fit_y_data"]?.boolValue
        self.splitsDeviceClasses = value["split_device_classes"]?.boolValue
        self.expandsLegend = value["expand_legend"]?.boolValue
    }
}
