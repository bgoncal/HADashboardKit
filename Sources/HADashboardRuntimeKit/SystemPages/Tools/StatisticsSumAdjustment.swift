import Foundation

/// The rules of the developer tools' Adjust a statistic (`dialog-statistics-adjust-sum`): where
/// to look for the periods around a moment, how a change is rounded and written, which periods
/// are the outliers, and what the adjustment sent to the server is.
public enum StatisticsSumAdjustment {
    /// How many periods are listed around the moment picked.
    public static let listed = 5
    /// How many outliers are listed.
    public static let outliers = 10

    /// The moment the dialog opens on: now, back to the last five minutes.
    public static func initialMoment(now: Date) -> Date {
        Date(timeIntervalSince1970: (now.timeIntervalSince1970 / 300).rounded(.down) * 300)
    }

    /// Where the hourly periods are searched: two hours before the moment to three after.
    public static func hourRange(around moment: Date) -> DateInterval {
        DateInterval(start: moment.addingTimeInterval(-2 * 3600), end: moment.addingTimeInterval(3 * 3600))
    }

    /// Where the five-minute periods are searched: ten minutes before the moment to fifteen after.
    public static func fiveMinuteRange(around moment: Date) -> DateInterval {
        DateInterval(start: moment.addingTimeInterval(-10 * 60), end: moment.addingTimeInterval(15 * 60))
    }

    /// The digits a statistic is written with: its entity's display precision, at least two.
    public static func precision(displayPrecision: Int?) -> Int {
        max(displayPrecision ?? 0, 2)
    }

    /// The digits a change is written with: small changes get more, so they do not round to zero.
    public static func fractionDigits(of change: Double?, precision: Int) -> Int {
        guard let change, change != 0, abs(change) < pow(10, -Double(precision)) else {
            return precision
        }
        return min(Int((-log10(abs(change))).rounded(.up)) + 1, 20)
    }

    /// A change rounded to the digits it is written with: what the new-value field starts on.
    public static func rounded(_ change: Double, precision: Int) -> Double {
        let multiple = pow(10, Double(fractionDigits(of: change, precision: precision)))
        return (change * multiple).rounded() / multiple
    }

    /// The periods with the adjustments made while the dialog is open written over what the
    /// server answers: the recorder works them in later, so a read right after can be stale.
    public static func applying(
        _ adjusted: [String: Double],
        to values: [ToolsStatisticValue]
    ) -> [ToolsStatisticValue] {
        guard !adjusted.isEmpty else {
            return values
        }
        return values.map { value in
            guard let change = adjusted[value.key] else {
                return value
            }
            var value = value
            value.change = change
            return value
        }
    }

    /// The ten periods that changed the most, largest first (`_fetchOutliers`): of every hour, its
    /// twelve five-minute periods when it has them all, the hour itself otherwise. The first
    /// five-minute period ever is left out: it counts the whole sum as its change.
    public static func outliers(
        hours: [ToolsStatisticValue],
        fiveMinutes: [ToolsStatisticValue]
    ) -> [ToolsStatisticValue] {
        guard !hours.isEmpty else {
            return []
        }
        var buckets = hours.map { (hour: Optional($0), fiveMinutes: [ToolsStatisticValue]()) }
        var orphans: [ToolsStatisticValue] = []
        var index = 0
        for value in fiveMinutes.dropFirst() {
            var matched = false
            while index < buckets.count {
                if let hour = buckets[index].hour, value.start >= hour.start, value.end <= hour.end {
                    buckets[index].fiveMinutes.append(value)
                    matched = true
                    break
                }
                index += 1
            }
            if !matched {
                orphans.append(value)
            }
        }
        buckets.append((hour: nil, fiveMinutes: orphans))
        var candidates: [ToolsStatisticValue] = []
        for bucket in buckets {
            if bucket.fiveMinutes.count != 12, let hour = bucket.hour {
                candidates.append(hour)
            } else {
                candidates.append(contentsOf: bucket.fiveMinutes)
            }
        }
        return Array(
            candidates.enumerated()
                .sorted { (abs($0.element.change ?? 0), -$0.offset) > (abs($1.element.change ?? 0), -$1.offset) }
                .map(\.element)
                .prefix(outliers)
        )
    }

    /// The request that sets a period's change to a new value: the difference with the stored
    /// change (the shown one is rounded), in the statistic's display unit.
    public static func request(
        statisticId: String,
        value: ToolsStatisticValue,
        newValue: Double,
        unit: String?
    ) -> SystemPagesServerRequest {
        .adjustStatisticsSum(
            statisticId: statisticId,
            start: value.startDate,
            adjustment: newValue - (value.change ?? 0),
            unit: unit.flatMap { $0.isEmpty ? nil : $0 }
        )
    }
}
