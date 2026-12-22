import Foundation

/// Something wrong with a statistic, as `recorder/validate_statistics` reports it
/// (`StatisticsValidationResult`): what, and for a changed unit or mean type, from what to what.
public struct StatisticIssue: Equatable, Sendable {
    public var type: StatisticIssueType
    /// The type as the server wrote it, said when this version does not know it.
    public var rawType: String
    public var statisticId: String
    /// `units_changed`: the unit the entity has now, and its class.
    public var stateUnit: String?
    public var stateUnitClass: String?
    /// `units_changed`: the unit the statistics were stored in.
    public var metadataUnit: String?
    /// `mean_type_changed`: the mean type the entity has now, and the one stored.
    public var stateMeanType: StatisticMeanType
    public var metadataMeanType: StatisticMeanType

    public init(
        type: StatisticIssueType,
        statisticId: String,
        stateUnit: String? = nil,
        stateUnitClass: String? = nil,
        metadataUnit: String? = nil,
        stateMeanType: StatisticMeanType = .none,
        metadataMeanType: StatisticMeanType = .none
    ) {
        self.type = type
        self.rawType = type.rawValue
        self.statisticId = statisticId
        self.stateUnit = stateUnit
        self.stateUnitClass = stateUnitClass
        self.metadataUnit = metadataUnit
        self.stateMeanType = stateMeanType
        self.metadataMeanType = metadataMeanType
    }

    /// An issue of a statistic's list in a `recorder/validate_statistics` answer.
    public init?(value: HADashboardValue, statisticId: String) {
        guard let rawType = value["type"]?.stringValue else {
            return nil
        }
        let data = value["data"]
        self.type = StatisticIssueType(rawValue: rawType)
        self.rawType = rawType
        self.statisticId = data?["statistic_id"]?.stringValue ?? statisticId
        self.stateUnit = data?["state_unit"]?.stringValue
        self.stateUnitClass = data?["state_unit_class"]?.stringValue
        self.metadataUnit = data?["metadata_unit"]?.stringValue
        self.stateMeanType = StatisticMeanType(value: data?["state_mean_type"])
        self.metadataMeanType = StatisticMeanType(value: data?["metadata_mean_type"])
    }
}
