import Foundation

/// The fields the recorder's statistics commands are sent with, as `src/data/recorder.ts` writes
/// them: dates as `toISOString`, what is not set left out.
enum ToolsStatisticsFields {
    /// `clearStatistics`: the ids, and the range's `start_time` and `end_time` when there is one.
    static func clear(_ statisticIds: [String], _ range: DateInterval?) -> HADashboardValue {
        var fields: [String: HADashboardValue] = ["statistic_ids": HADashboardValue(statisticIds)]
        if let range {
            fields["start_time"] = .string(ToolsDate.iso(range.start))
            fields["end_time"] = .string(ToolsDate.iso(range.end))
        }
        return .object(fields)
    }

    /// `fetchStatistics`: the start, the ids and the period, and the end and types when set.
    static func during(
        start: Date,
        end: Date?,
        statisticIds: [String],
        period: ToolsStatisticsPeriod,
        types: [String]?
    ) -> HADashboardValue {
        var fields: [String: HADashboardValue] = [
            "start_time": .string(ToolsDate.iso(start)),
            "statistic_ids": HADashboardValue(statisticIds),
            "period": .string(period.rawValue),
        ]
        if let end {
            fields["end_time"] = .string(ToolsDate.iso(end))
        }
        if let types {
            fields["types"] = HADashboardValue(types)
        }
        return .object(fields)
    }
}
