import Foundation

/// What the recorder says of a statistic: its name, for one that is not an entity, and the unit
/// it keeps it in. One entry of the server's `recorder/get_statistics_metadata`.
public struct DashboardStatisticMetadata: Equatable, Sendable {
    public let statisticId: String
    public let name: String?
    /// `statistics_unit_of_measurement`.
    public let unit: String?
    /// Whether it keeps a mean, a minimum and a maximum.
    public let hasMean: Bool
    /// Whether it keeps a sum, and what changed.
    public let hasSum: Bool

    public init(
        statisticId: String,
        name: String? = nil,
        unit: String? = nil,
        hasMean: Bool = true,
        hasSum: Bool = false
    ) {
        self.statisticId = statisticId
        self.name = name
        self.unit = unit
        self.hasMean = hasMean
        self.hasSum = hasSum
    }

    public init?(_ value: HADashboardValue) {
        guard let statisticId = value["statistic_id"]?.stringValue else {
            return nil
        }
        self.init(
            statisticId: statisticId,
            name: value["name"]?.stringValue,
            unit: value["statistics_unit_of_measurement"]?.stringValue,
            hasMean: value["mean_type"]?.intValue.map { $0 != StatisticMeanType.none.rawValue }
                ?? value["has_mean"]?.boolValue ?? true,
            hasSum: value["has_sum"]?.boolValue ?? false
        )
    }

    /// Whether a statistic is kept by an integration rather than of an entity: `domain:name`.
    public static func isExternal(_ statisticId: String) -> Bool {
        statisticId.contains(":")
    }
}
