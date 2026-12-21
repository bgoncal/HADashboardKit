import Foundation

/// One line or one set of bars of a `statistics-graph` card: one figure (`mean`, `max`, `sum`…)
/// of one statistic over its periods, as the frontend's `generateStatisticsChartData` makes them.
public struct StatisticsGraphSeries: Equatable, Sendable {
    /// One period's figure.
    public struct Point: Equatable, Sendable {
        public let start: Date
        public let end: Date
        public let value: Double

        public init(start: Date, end: Date, value: Double) {
            self.start = start
            self.end = end
            self.value = value
        }
    }

    /// What lies between a statistic's lowest and highest over one period, filled on a line chart.
    public struct Band: Equatable, Sendable {
        public let date: Date
        public let low: Double
        public let high: Double

        public init(date: Date, low: Double, high: Double) {
            self.date = date
            self.low = low
            self.high = high
        }
    }

    /// `<statistic>-<type>`.
    public let id: String
    public let statisticId: String
    public let type: HADashboardStatisticType
    /// Which of the charts' colours the statistic takes, in the order the statistics came; a
    /// statistic's figures share it.
    public let colorIndex: Int
    /// Drawn at half its colour: the edges of a band around an average, and what is counted next
    /// to the state it counts.
    public let isFaint: Bool
    public let points: [Point]
    /// The band this series is drawn over: on the average's line, its lowest and highest.
    public let band: [Band]

    public init(
        statisticId: String,
        type: HADashboardStatisticType,
        colorIndex: Int,
        isFaint: Bool = false,
        points: [Point],
        band: [Band] = []
    ) {
        self.id = "\(statisticId)-\(type.rawValue)"
        self.statisticId = statisticId
        self.type = type
        self.colorIndex = colorIndex
        self.isFaint = isFaint
        self.points = points
        self.band = band
    }

    /// How the frontend tells a reading that is recent enough to end a line from an old one: the
    /// statistics are five minutes to a period, ten minutes is leeway.
    static let currentStateLeeway: TimeInterval = 600

    /// The series of a chart, statistic by statistic in the order given, each figure asked for
    /// that the statistic has, as `generateStatisticsChartData` makes them.
    ///
    /// - Parameters:
    ///   - statistics: each statistic's periods, oldest first.
    ///   - types: the figures asked for, in the order the configuration lists them.
    ///   - isLine: whether the chart is a line chart; a line ends where its last period ends,
    ///     and at the reading now when that is recent.
    ///   - isStacked: whether the series pile up, which draws no band.
    ///   - currentValues: each entity's reading now, which a line chart ends on.
    public static func make(
        statistics: [(statisticId: String, points: [DashboardStatisticsPoint])],
        types: [HADashboardStatisticType],
        isLine: Bool,
        isStacked: Bool = false,
        currentValues: [String: Double] = [:],
        now: Date
    ) -> [StatisticsGraphSeries] {
        let lastStart = statistics.compactMap { $0.points.last?.start }.max() ?? now
        let endTime = min(lastStart, now)
        let showsCurrentState = now.timeIntervalSince(endTime) <= currentStateLeeway
        var series: [StatisticsGraphSeries] = []
        for (index, statistic) in statistics.enumerated() {
            let points = statistic.points
            func has(_ type: HADashboardStatisticType) -> Bool {
                types.contains(type) && points.contains { $0.value(of: type) != nil }
            }
            let hasMean = has(.mean), hasMin = has(.min), hasMax = has(.max)
            let drawsBand = isLine && !isStacked && [hasMean, hasMin, hasMax].filter { $0 }.count > 1
            let hasState = types.contains(.state)
            var firstSum: Double?
            for type in types where has(type) {
                let isBandEdge = drawsBand && (type == .min || type == .max)
                var values: [Point] = []
                var previousStart: Date?
                for point in points where point.start != previousStart {
                    previousStart = point.start
                    guard point.start <= now else {
                        continue
                    }
                    let value: Double?
                    if type == .sum {
                        if let first = firstSum {
                            value = (point.sum ?? 0) - first
                        } else {
                            firstSum = point.sum
                            value = 0
                        }
                    } else {
                        value = point.value(of: type)
                    }
                    if let value {
                        values.append(Point(start: point.start, end: min(point.end, now), value: value))
                    }
                }
                if isLine, let last = values.last {
                    // A line runs to where its last period ends.
                    values.append(Point(start: last.end, end: last.end, value: last.value))
                    if showsCurrentState, !isStacked, type != .sum, type != .change,
                       let current = currentValues[statistic.statisticId] {
                        values.append(Point(start: now, end: now, value: current))
                    }
                }
                let band: [Band] = drawsBand && type == (hasMean ? .mean : .max) ? points.compactMap { point in
                    guard let low = point.min ?? point.mean, let high = point.max ?? point.mean else {
                        return nil
                    }
                    return Band(date: point.start, low: low, high: high)
                } : []
                series.append(StatisticsGraphSeries(
                    statisticId: statistic.statisticId,
                    type: type,
                    colorIndex: index,
                    isFaint: (isBandEdge && hasMin && hasMax && hasMean) || (hasState && [.change, .sum].contains(type)),
                    points: values,
                    band: band
                ))
            }
        }
        return series
    }
}
