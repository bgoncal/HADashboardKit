import Foundation
import HADashboardTVKit

/// Stands in for what a server would have recorded of the preview home's energy: a sunny day, with breakfast,
/// lunch and dinner.
enum DemoEnergy {
    static func statistics(_ request: DashboardStatisticsRequest) -> [String: [DashboardStatisticsPoint]] {
        let calendar = Calendar.current
        let (unit, value): (Calendar.Component, Int) = switch request.period {
        case .fiveMinutes: (.minute, 5)
        case .day: (.day, 1)
        case .month: (.month, 1)
        default: (.hour, 1)
        }
        var starts: [Date] = []
        var next = request.start
        while next < min(request.end ?? Date(), Date()) {
            starts.append(next)
            next = calendar.date(byAdding: unit, value: value, to: next) ?? .distantFuture
        }
        return Dictionary(uniqueKeysWithValues: request.statisticIds.map { id in
            (id, starts.map { start in
                let end = calendar.date(byAdding: unit, value: value, to: start) ?? start
                let hours = end.timeIntervalSince(start) / 3600
                // A part of the day has its own hour; longer ones are as many days.
                let hour = Double(calendar.component(.hour, from: start))
                    + Double(calendar.component(.minute, from: start)) / 60
                let wobble = 1 + 0.2 * sin(start.timeIntervalSinceReferenceDate / 40000)
                let rate = hours >= 24 ? (0 ..< 24).reduce(0) { $0 + power(id, at: Double($1)) } / 24 : power(
                    id,
                    at: hour
                )
                return request.types == [.mean]
                    ? DashboardStatisticsPoint(start: start, end: end, mean: rate * wobble)
                    : DashboardStatisticsPoint(start: start, end: end, change: abs(rate) * hours * wobble)
            })
        })
    }

    static func metadata(_ ids: [String]) -> [String: DashboardStatisticMetadata] {
        Dictionary(uniqueKeysWithValues: ids.map { id in
            let unit = id.contains("water") || id.contains("gas") ? "m³" : "kWh"
            return (id, DashboardStatisticMetadata(statisticId: id, unit: unit))
        })
    }

    private static func bump(_ hour: Double, at peak: Double, width: Double) -> Double {
        exp(-pow(hour - peak, 2) / width)
    }

    /// In kW, or the unit of the meter an hour.
    private static func power(_ id: String, at hour: Double) -> Double {
        let sun = max(0, 3.2 * sin((hour - 7) / 10 * .pi)) * (hour > 7 && hour < 17 ? 1 : 0)
        let used = 0.5 + 1.2 * bump(hour, at: 7.5, width: 2) + 0.9 * bump(hour, at: 12.5, width: 2)
            + 1.9 * bump(hour, at: 19, width: 4)
        let left = sun * 1.25 - used
        let battery = left > 0 ? min(left, 0.9) : max(left, hour > 17 ? -0.8 : 0)
        let grid = left - battery
        switch id.dropFirst("sensor.".count) {
        case "solar_roof", "solar_power": return sun
        case "solar_shed": return sun * 0.25
        case "battery_in": return max(battery, 0)
        case "battery_out": return max(-battery, 0)
        case "battery_power": return -battery
        case "grid_export": return max(grid, 0)
        case "grid_import": return max(-grid, 0)
        case "grid_power": return -grid
        case "grid_cost": return max(-grid, 0) * 0.26
        case "grid_compensation": return max(grid, 0) * 0.08
        case "gas": return 0.02 + 0.2 * bump(hour, at: 7, width: 1) + 0.18 * bump(hour, at: 18, width: 2)
        case "gas_cost": return power("sensor.gas", at: hour) * 1.2
        case "boiler_gas": return power("sensor.gas", at: hour) * 0.85
        case "water": return 0.004 + 0.06 * bump(hour, at: 7, width: 1) + 0.03 * bump(hour, at: 19, width: 3)
        case "shower_water": return 0.045 * bump(hour, at: 7, width: 1)
        case "washer_water": return 0.02 * bump(hour, at: 11, width: 1)
        case "heat_pump_energy": return used * 0.38
        case "ev_charger_energy": return 0.5 * bump(hour, at: 2, width: 3)
        case "kitchen_energy": return used * 0.3
        case "oven_energy": return 0.55 * bump(hour, at: 19, width: 1)
        case "fridge_energy": return 0.05
        case "washer_energy": return 0.4 * bump(hour, at: 11, width: 1)
        case "office_energy": return hour > 8 && hour < 18 ? 0.12 : 0.02
        case "router_energy", "doorbell_energy": return 0.004
        default: return 0
        }
    }
}
