import Foundation

/// What a `statistic` card asks of the recorder: one statistic's figures over one period, the
/// server's `recorder/statistic_during_period`.
public struct DashboardStatisticRequest: Equatable, Sendable {
    /// An entity, or an external statistic (`domain:name`).
    public let statisticId: String
    /// The period as the server reads it: one of `calendar`, `fixed_period` or `rolling_window`,
    /// written as the card's configuration writes it.
    public let period: [String: HADashboardValue]

    public init(statisticId: String, period: [String: HADashboardValue]) {
        self.statisticId = statisticId
        self.period = period
    }

    /// The period between two moments, as a card that follows the energy dashboard's dates asks.
    public init(statisticId: String, start: Date, end: Date) {
        self.init(statisticId: statisticId, period: ["fixed_period": .object([
            "start": .string(DashboardStatisticsRequest.timestamp(start)),
            "end": .string(DashboardStatisticsRequest.timestamp(end)),
        ])])
    }

    /// The command's fields, as the frontend's `fetchStatistic` sends them: the period's kind
    /// (`calendar`, `fixed_period`, `rolling_window`) beside the statistic, a fixed period's
    /// `start` and `end` as the server's `start_time` and `end_time`.
    public var message: [String: HADashboardValue] {
        var message: [String: HADashboardValue] = ["statistic_id": .string(statisticId)]
        for (kind, value) in period {
            guard kind == "fixed_period", let fixed = value.objectValue else {
                message[kind] = value
                continue
            }
            var times: [String: HADashboardValue] = [:]
            times["start_time"] = fixed["start_time"] ?? fixed["start"]
            times["end_time"] = fixed["end_time"] ?? fixed["end"]
            message[kind] = .object(times)
        }
        return message
    }
}
