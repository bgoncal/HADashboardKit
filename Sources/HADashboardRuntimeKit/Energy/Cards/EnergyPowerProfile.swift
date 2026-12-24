import Foundation

/// The series of the "Power profile" chart (`power-sources-graph`): the power of each kind of source over a
/// stretch in kW, and what the home used, worked out as the frontend's `generatePowerSourcesGraphData` does.
///
/// A grid and a battery go both ways: what came from them is over nothing, and what went into them under it.
public struct EnergyPowerProfile: Equatable, Sendable {
    public struct Series: Equatable, Sendable {
        /// `.solar`, `.batteryOut` and `.gridConsumption` over nothing, `.batteryIn` and `.gridReturn` under.
        public let category: EnergySourcesTableCategory
        /// At the same moments in every series.
        public let points: [EnergyChartPoint]
    }

    /// In the order they are piled up in, from nothing outwards.
    public let series: [Series]
    /// What the home used, never less than nothing.
    public let usage: [EnergyChartPoint]

    /// - Parameters:
    ///   - statistics: the means of the live meters in kW, by statistic.
    ///   - now: what the live meters read now, for a stretch that reaches the present.
    public init(
        preferences: EnergyDashboardPreferences,
        statistics: [String: [DashboardStatisticsPoint]],
        now: (date: Date, kilowatts: (String) -> Double?)? = nil
    ) {
        func power(_ meters: [String?]) -> [Date: Double]? {
            let meters = meters.compactMap { $0 }
            guard !meters.isEmpty else {
                return nil
            }
            var sums: [Date: Double] = [:]
            for meter in meters {
                for point in statistics[meter] ?? [] {
                    guard let mean = point.mean else {
                        continue
                    }
                    // In the middle of what it is the mean of.
                    sums[point.start.addingTimeInterval(point.end.timeIntervalSince(point.start) / 2), default: 0] +=
                        mean
                }
                if let now, let reading = now.kilowatts(meter) {
                    sums[now.date, default: 0] += reading
                }
            }
            return sums
        }

        let solar = power(preferences.solarSources.map(\.rateStatistic))
        let battery = power(preferences.batterySources.map(\.rateStatistic))
        let grid = power(preferences.gridSources.map(\.rateStatistic))
        let moments = Set([solar, battery, grid].compactMap { $0 }.flatMap(\.keys)).sorted()
        func points(_ values: [Date: Double], _ part: (Double) -> Double) -> [EnergyChartPoint] {
            var last = 0.0
            return moments.map { moment in
                // A meter that missed one is taken to have gone on.
                last = values[moment] ?? last
                return EnergyChartPoint(start: moment, value: part(last))
            }
        }
        var series: [Series] = []
        for (values, out, back) in [
            (solar, EnergySourcesTableCategory.solar, nil as EnergySourcesTableCategory?),
            (battery, .batteryOut, .batteryIn),
            (grid, .gridConsumption, .gridReturn),
        ] {
            guard let values else {
                continue
            }
            series.append(Series(category: out, points: points(values) { max($0, 0) }))
            if let back {
                series.append(Series(category: back, points: points(values) { min($0, 0) }))
            }
        }
        self.series = series
        self.usage = moments.indices.map { index in
            EnergyChartPoint(start: moments[index], value: max(0, series.reduce(0) { $0 + $1.points[index].value }))
        }
    }

    public var isEmpty: Bool {
        usage.isEmpty
    }
}
