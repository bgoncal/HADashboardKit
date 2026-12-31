import Foundation
import HADashboardKit

public extension DashboardStatisticsRequest {
    /// The means of the live meters of the sources over a stretch, in kW: what the power profile
    /// (`EnergyPowerProfile`) is drawn of. `nil` for a home without a live meter.
    static func power(of preferences: EnergyDashboardPreferences, over range: EnergyDateRange) -> Self? {
        let meters = preferences.sources.compactMap(\.rateStatistic)
        guard !meters.isEmpty else {
            return nil
        }
        return Self(
            statisticIds: meters,
            start: range.start,
            end: range.end,
            period: powerPeriod(over: range),
            types: [.mean],
            units: ["power": "kW"]
        )
    }

    /// The parts the live meters are read in: enough to see the shape of a day, and few enough to draw.
    static func powerPeriod(over range: EnergyDateRange) -> HADashboardStatisticsGraphPeriod {
        switch range.end.timeIntervalSince(range.start) {
        case ...(2 * 86400): .fiveMinutes
        case ...(64 * 86400): .hour
        default: .day
        }
    }
}
