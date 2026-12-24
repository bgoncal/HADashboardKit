import Foundation
import HADashboardTVKit

/// Stands in for what a server would have recorded.
enum DemoRecorder {
    static func history(of entityId: String, hours: Int) -> [DashboardHistoryPoint] {
        let start = Date().addingTimeInterval(-Double(hours) * 3600)
        func point(_ hour: Double, _ state: String) -> DashboardHistoryPoint {
            DashboardHistoryPoint(date: start.addingTimeInterval(hour * 3600), state: state)
        }
        switch entityId {
        case "sensor.temperature":
            return (0 ..< hours * 4).map { point(Double($0) / 4, reading(at: Double($0) / 4, around: 20.6)) }
        case "sensor.kitchen":
            return (0 ..< hours * 4).map { point(Double($0) / 4, reading(at: Double($0) / 4 + 2, around: 19)) }
        case "lock.front_door":
            return [
                point(0, "locked"),
                point(7, "unlocked"),
                point(8.5, "locked"),
                point(16, "unlocked"),
                point(16.4, "locked"),
            ]
        case "climate.living_room":
            return [point(0, "heat"), point(4, "off"), point(12, "heat"), point(17, "off")]
        default:
            return []
        }
    }

    static func statistics(_ request: DashboardStatisticsRequest) -> [String: [DashboardStatisticsPoint]] {
        let calendar = Calendar.current
        let (unit, value): (Calendar.Component, Int) = switch request.period {
        case .fiveMinutes: (.minute, 5)
        case .day: (.day, 1)
        case .week: (.day, 7)
        case .month: (.month, 1)
        default: (.hour, 1)
        }
        // A period starts where the clock or the calendar does.
        var starts = [calendar.dateInterval(of: unit, for: request.start)?.start ?? request.start]
        while let last = starts.last, let next = calendar.date(byAdding: unit, value: value, to: last), next < Date() {
            starts.append(next)
        }
        return Dictionary(uniqueKeysWithValues: request.statisticIds.map { id in
            (id, starts.enumerated().map { index, start in
                let end = calendar.date(byAdding: unit, value: value, to: start) ?? start
                let wave = sin(Double(index) * 0.9)
                return id == "sensor.heat_pump"
                    ? DashboardStatisticsPoint(start: start, end: end, change: 9 + wave * 3)
                    : DashboardStatisticsPoint(
                        start: start,
                        end: end,
                        mean: 20 + wave,
                        min: 18.5 + wave,
                        max: 22 + wave
                    )
            })
        })
    }

    private static func reading(at hour: Double, around base: Double) -> String {
        String(format: "%.1f", base + 1.6 * sin(hour / 24 * 2 * .pi) + 0.2 * sin(hour * 3))
    }
}
