import Foundation

/// What can be done about a statistic whose unit changed (`dialog-statistics-fix-units-changed`'s
/// `_action`).
public enum StatisticsUnitsFix: String, CaseIterable, Sendable {
    /// Say the stored values were in the entity's unit, without converting them.
    case update
    /// Delete the stored values, for good.
    case clear

    /// The request that does it for an issue.
    public func request(for issue: StatisticIssue) -> SystemPagesServerRequest {
        switch self {
        case .update:
            .updateStatisticsMetadata(
                statisticId: issue.statisticId,
                unit: issue.stateUnit,
                unitClass: issue.stateUnitClass
            )
        case .clear:
            .clearStatistics(statisticIds: [issue.statisticId], range: nil)
        }
    }
}
