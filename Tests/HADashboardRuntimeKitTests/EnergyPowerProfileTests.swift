import Foundation
@testable import HADashboardRuntimeKit
import HAKit
import Testing

/// The power profile, and the readings and the request it is made of.
struct EnergyPowerProfileTests {
    private let preferences = EnergyDashboardPreferences(sources: [
        .grid(EnergyGridSource(importStatistic: "grid", rateStatistic: "grid.w")),
        .solar(EnergySolarSource(statistic: "solar", rateStatistic: "solar.w")),
        .solar(EnergySolarSource(statistic: "shed", rateStatistic: "shed.w")),
        .battery(EnergyBatterySource(chargeStatistic: "in", dischargeStatistic: "out", rateStatistic: "battery.w")),
    ])

    private func points(_ means: [Double?]) -> [DashboardStatisticsPoint] {
        means.enumerated().map { index, mean in
            DashboardStatisticsPoint(
                start: EnergyFixtures.start(index),
                end: EnergyFixtures.start(index + 1),
                mean: mean
            )
        }
    }

    @Test func whatGoesBackIsUnderNothing() {
        let profile = EnergyPowerProfile(preferences: preferences, statistics: [
            "grid.w": points([1, -2]), "solar.w": points([0, 3]), "shed.w": points([0, 1]),
            "battery.w": points([0.5, -1]),
        ])
        #expect(profile.series.map(\.category) == [.solar, .batteryOut, .batteryIn, .gridConsumption, .gridReturn])
        #expect(profile.series.map { $0.points.map(\.value) } == [[0, 4], [0.5, 0], [0, -1], [1, 0], [0, -2]])
        #expect(profile.usage.map(\.value) == [1.5, 1])
        // In the middle of the hour it is the mean of.
        #expect(profile.usage.first?.start == EnergyFixtures.start(0).addingTimeInterval(1800))
        #expect(!profile.isEmpty)
    }

    @Test func aMeterThatMissedOneIsTakenToHaveGoneOn() {
        let profile = EnergyPowerProfile(preferences: preferences, statistics: [
            "grid.w": points([1, nil, 1]), "solar.w": points([0, 2, 2]),
        ])
        #expect(profile.series.first { $0.category == .gridConsumption }?.points.map(\.value) == [1, 1, 1])
    }

    @Test func itEndsWithWhatTheMetersReadNow() {
        let now = EnergyFixtures.start(5)
        let profile = EnergyPowerProfile(
            preferences: preferences,
            statistics: ["grid.w": points([1])],
            now: (now, { $0 == "grid.w" ? 0.4 : nil })
        )
        #expect(profile.usage.last == EnergyChartPoint(start: now, value: 0.4))
        #expect(EnergyPowerProfile(preferences: preferences, statistics: [:]).isEmpty)
        #expect(EnergyPowerProfile(preferences: EnergyDashboardPreferences(), statistics: [:]).series.isEmpty)
    }

    private func entity(_ state: String, _ unit: String?) throws -> HAEntity {
        try HAEntity(
            entityId: "sensor.meter",
            state: state,
            lastChanged: Date(),
            lastUpdated: Date(),
            attributes: unit.map { ["unit_of_measurement": $0] } ?? [:],
            context: .init(id: "", userId: nil, parentId: nil)
        )
    }

    @Test func readingsAreInOneUnit() throws {
        #expect(try EnergyLiveReading.watts(entity("1.5", "kW")) == 1500)
        #expect(try EnergyLiveReading.watts(entity("80", "W")) == 80)
        #expect(try EnergyLiveReading.watts(entity("unavailable", "W")) == nil)
        #expect(EnergyLiveReading.watts(nil) == nil)
        #expect(try EnergyLiveReading.flow(entity("0.6", "m³/h")) == 10)
        #expect(try EnergyLiveReading.flow(entity("2", "L/s")) == 120)
        #expect(try EnergyLiveReading.flow(entity("7", "buckets")) == 7)
        #expect(try EnergyLiveReading.flow(entity("7", nil)) == 7)
    }

    @Test func aRequestSaysItsUnitsOnlyWhenItHasSome() {
        func request(_ units: [String: String]) -> DashboardStatisticsRequest {
            DashboardStatisticsRequest(
                statisticIds: ["grid"],
                start: EnergyFixtures.start(0),
                period: .hour,
                types: [.change],
                units: units
            )
        }
        #expect(request([:]).message["units"] == nil)
        #expect(request(["energy": "kWh"]).message["units"] == ["energy": "kWh"])
    }
}
