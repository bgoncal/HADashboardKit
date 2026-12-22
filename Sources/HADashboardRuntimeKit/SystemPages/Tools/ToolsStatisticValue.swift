import Foundation

/// A period of a statistic (`StatisticValue`), as `recorder/statistics_during_period` answers:
/// when it starts and ends, and what was asked of it.
public struct ToolsStatisticValue: Identifiable, Equatable, Sendable {
    /// Milliseconds since 1970, as the server sends them.
    public var start: Double
    public var end: Double
    public var change: Double?
    public var mean: Double?
    public var min: Double?
    public var max: Double?

    public var id: String { key }

    /// What tells a period from another: `start-end`, as the adjust dialog keys its adjustments.
    public var key: String {
        "\(Int64(start))-\(Int64(end))"
    }

    public var startDate: Date {
        Date(timeIntervalSince1970: start / 1000)
    }

    public var endDate: Date {
        Date(timeIntervalSince1970: end / 1000)
    }

    public init(
        start: Double,
        end: Double,
        change: Double? = nil,
        mean: Double? = nil,
        min: Double? = nil,
        max: Double? = nil
    ) {
        self.start = start
        self.end = end
        self.change = change
        self.mean = mean
        self.min = min
        self.max = max
    }

    public init?(value: HADashboardValue) {
        guard let start = value["start"]?.doubleValue, let end = value["end"]?.doubleValue else {
            return nil
        }
        self.init(
            start: start,
            end: end,
            change: value["change"]?.doubleValue,
            mean: value["mean"]?.doubleValue,
            min: value["min"]?.doubleValue,
            max: value["max"]?.doubleValue
        )
    }

    /// A statistic's periods in a `recorder/statistics_during_period` answer; none when the answer
    /// does not hold the statistic.
    public static func values(of statisticId: String, in answer: HADashboardValue) -> [ToolsStatisticValue] {
        (answer[statisticId]?.arrayValue ?? []).compactMap(ToolsStatisticValue.init(value:))
    }
}
