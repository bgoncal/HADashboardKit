import Foundation

/// The rules of the developer tools' Delete statistics in a time range
/// (`dialog-statistics-clear-range`): the range it opens on, whether a range can be cleared, and
/// what is read to show what would be deleted.
public enum StatisticsClearRange {
    /// Longer ranges are previewed by the hour, to keep the preview fast.
    public static let longestFiveMinutePreview: TimeInterval = 3 * 24 * 3600

    /// The range the dialog opens on: the day up to now, back to the last five minutes.
    public static func initialRange(now: Date) -> DateInterval {
        let end = StatisticsSumAdjustment.initialMoment(now: now)
        return DateInterval(start: end.addingTimeInterval(-24 * 3600), end: end)
    }

    /// Whether a range can be cleared: it ends after it starts.
    public static func isValid(start: Date, end: Date) -> Bool {
        start < end
    }

    /// What is shown of the statistic: its mean when it has one, how much it changed otherwise.
    public static func types(for meanType: StatisticMeanType) -> [String] {
        meanType != .none ? ["mean", "min", "max"] : ["change"]
    }

    /// The period the preview is first read in.
    public static func previewPeriod(start: Date, end: Date) -> ToolsStatisticsPeriod {
        end.timeIntervalSince(start) <= longestFiveMinutePreview ? .fiveMinutes : .hour
    }

    /// Where the preview starts: the recorder also clears the period the range starts in.
    public static func periodStart(_ date: Date, period: ToolsStatisticsPeriod) -> Date {
        Date(timeIntervalSince1970: (date.timeIntervalSince1970 / period.duration).rounded(.down) * period.duration)
    }

    /// The request that reads the preview of a range in a period.
    public static func previewRequest(
        statisticId: String,
        start: Date,
        end: Date,
        period: ToolsStatisticsPeriod,
        meanType: StatisticMeanType
    ) -> SystemPagesServerRequest {
        .statisticsDuringPeriod(
            start: periodStart(start, period: period),
            end: end,
            statisticIds: [statisticId],
            period: period,
            types: types(for: meanType)
        )
    }
}
