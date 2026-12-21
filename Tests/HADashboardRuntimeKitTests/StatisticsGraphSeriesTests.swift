import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The lines and bars of a statistics graph, against what the frontend's
/// `generateStatisticsChartData` makes of the same statistics.
struct StatisticsGraphSeriesTests {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func hour(_ index: Int, mean: Double? = nil, min: Double? = nil, max: Double? = nil, sum: Double? = nil)
        -> DashboardStatisticsPoint {
        DashboardStatisticsPoint(
            start: start.addingTimeInterval(Double(index) * 3600),
            end: start.addingTimeInterval(Double(index + 1) * 3600),
            mean: mean,
            min: min,
            max: max,
            sum: sum
        )
    }

    @Test func anAverageWithItsLowestAndHighestIsALineOverABand() {
        let series = StatisticsGraphSeries.make(
            statistics: [("sensor.power", [hour(0, mean: 10, min: 5, max: 15), hour(1, mean: 12, min: 8, max: 20)])],
            types: [.mean, .min, .max],
            isLine: true,
            now: start.addingTimeInterval(5 * 3600)
        )
        #expect(series.map(\.id) == ["sensor.power-mean", "sensor.power-min", "sensor.power-max"])
        #expect(series.map(\.isFaint) == [false, true, true])
        #expect(series[0].band == [
            .init(date: start, low: 5, high: 15),
            .init(date: start.addingTimeInterval(3600), low: 8, high: 20),
        ])
        // The line runs to where its last hour ends.
        #expect(series[0].points.map(\.value) == [10, 12, 12])
        #expect(series[0].points.last?.start == start.addingTimeInterval(2 * 3600))
        #expect(series[1].band.isEmpty)
    }

    @Test func aRecentLineEndsOnTheReadingNow() {
        let now = start.addingTimeInterval(3600 + 300)
        let series = StatisticsGraphSeries.make(
            statistics: [("sensor.power", [hour(0, mean: 10), hour(1, mean: 12)])],
            types: [.mean],
            isLine: true,
            currentValues: ["sensor.power": 30],
            now: now
        )
        #expect(series[0].points.last == .init(start: now, end: now, value: 30))
    }

    @Test func aSumCountsFromTheFirstPeriodAndAFigureNotKeptIsLeftOut() {
        let series = StatisticsGraphSeries.make(
            statistics: [("sensor.energy", [hour(0, sum: 100), hour(1, sum: 104), hour(2, sum: 110)])],
            types: [.sum, .mean],
            isLine: false,
            now: start.addingTimeInterval(10 * 3600)
        )
        #expect(series.map(\.type) == [.sum])
        #expect(series[0].points.map(\.value) == [0, 4, 10])
    }

    @Test func eachStatisticTakesTheNextColour() {
        let series = StatisticsGraphSeries.make(
            statistics: [("sensor.a", [hour(0, mean: 1)]), ("sensor.b", [hour(0, mean: 2)])],
            types: [.mean],
            isLine: false,
            now: start.addingTimeInterval(10 * 3600)
        )
        #expect(series.map(\.colorIndex) == [0, 1])
    }

    @Test func theRequestsSayWhatTheServerIsAsked() {
        let request = DashboardStatisticsRequest(
            statisticIds: ["sensor.power"],
            start: Date(timeIntervalSince1970: 0),
            period: .day,
            types: [.mean, .max]
        )
        #expect(request.message == [
            "start_time": "1970-01-01T00:00:00.000Z",
            "statistic_ids": ["sensor.power"],
            "period": "day",
            "types": ["mean", "max"],
        ])
        let single = DashboardStatisticRequest(
            statisticId: "sensor.power",
            start: Date(timeIntervalSince1970: 0),
            end: Date(timeIntervalSince1970: 86400)
        )
        #expect(single.message == [
            "statistic_id": "sensor.power",
            "fixed_period": ["start_time": "1970-01-01T00:00:00.000Z", "end_time": "1970-01-02T00:00:00.000Z"],
        ])
        // The server reads the period's kind beside the statistic, not under a `period` key.
        let calendar = DashboardStatisticRequest(statisticId: "sensor.power", period: ["calendar": ["period": "day"]])
        #expect(calendar.message == ["statistic_id": "sensor.power", "calendar": ["period": "day"]])
    }

    @Test func metadataIsReadFromTheServersAnswer() {
        let metadata = DashboardStatisticMetadata([
            "statistic_id": "sensor.power",
            "name": "Power",
            "statistics_unit_of_measurement": "W",
        ])
        #expect(metadata == DashboardStatisticMetadata(statisticId: "sensor.power", name: "Power", unit: "W"))
        #expect(DashboardStatisticMetadata(["name": "Power"]) == nil)
        #expect(DashboardStatisticMetadata.isExternal("sensor:power"))
        #expect(!DashboardStatisticMetadata.isExternal("sensor.power"))
    }
}
