import Foundation

/// What a card asks of the recorder's long-term statistics: the server's
/// `recorder/statistics_during_period`, which answers with each statistic's figures one period at
/// a time, oldest first.
public struct DashboardStatisticsRequest: Equatable, Sendable {
    /// Entities, or external statistics (`domain:name`).
    public let statisticIds: [String]
    public let start: Date
    /// `nil` for up to now.
    public let end: Date?
    /// How long each period is: `5minute`, `hour`, `day`, `week` or `month`.
    public let period: HADashboardStatisticsGraphPeriod
    /// Which figures to read of each period.
    public let types: [HADashboardStatisticType]

    public init(
        statisticIds: [String],
        start: Date,
        end: Date? = nil,
        period: HADashboardStatisticsGraphPeriod,
        types: [HADashboardStatisticType]
    ) {
        self.statisticIds = statisticIds
        self.start = start
        self.end = end
        self.period = period
        self.types = types
    }

    /// The command's fields, as the frontend's `fetchStatistics` sends them.
    public var message: [String: HADashboardValue] {
        var message: [String: HADashboardValue] = [
            "start_time": .string(Self.timestamp(start)),
            "statistic_ids": .array(statisticIds.map { .string($0) }),
            "period": .string(period.rawValue),
            "types": .array(types.map { .string($0.rawValue) }),
        ]
        if let end {
            message["end_time"] = .string(Self.timestamp(end))
        }
        return message
    }

    static func timestamp(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.string(from: date)
    }
}
