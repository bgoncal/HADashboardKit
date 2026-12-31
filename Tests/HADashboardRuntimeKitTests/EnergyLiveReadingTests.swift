import Foundation
@testable import HADashboardRuntimeKit
import HADashboardStrategiesKit
import HAKit
import Testing

/// What the live meters of the energy dashboard read together, and the request for what they read before.
struct EnergyLiveReadingTests {
    private func lookup(_ readings: [String: (String, String?)]) -> (String) -> HAEntity? {
        { id in
            readings[id].flatMap { state, unit in
                try? HAEntity(
                    entityId: id,
                    state: state,
                    lastChanged: Date(timeIntervalSince1970: 0),
                    lastUpdated: Date(timeIntervalSince1970: 0),
                    attributes: unit.map { ["unit_of_measurement": $0] } ?? [:],
                    context: .init(id: "", userId: nil, parentId: nil)
                )
            }
        }
    }

    private let electricity: [EnergySource] = [
        .grid(EnergyGridSource(importStatistic: "grid", rateStatistic: "sensor.grid")),
        .solar(EnergySolarSource(statistic: "solar", rateStatistic: "sensor.solar")),
        .battery(EnergyBatterySource(chargeStatistic: "in", rateStatistic: "sensor.battery")),
    ]

    @Test func theHomeDrawsWhatComesInLessWhatGoesBack() {
        let preferences = EnergyDashboardPreferences(sources: electricity)
        #expect(EnergyLiveReading.homePower(preferences, entity: lookup([
            "sensor.grid": ("-0.6", "kW"), "sensor.solar": ("2400", "W"), "sensor.battery": ("-500", "W"),
        ])) == 1300)
        // Panels that draw a little at night make nothing.
        #expect(EnergyLiveReading.homePower(preferences, entity: lookup([
            "sensor.grid": ("300", "W"), "sensor.solar": ("-5", "W"),
        ])) == 300)
        #expect(EnergyLiveReading.homePower(preferences, entity: lookup(["sensor.grid": ("-50", "W")])) == 0)
        #expect(EnergyLiveReading.homePower(preferences, entity: { _ in nil }) == 0)
    }

    @Test func theHomesOwnMeterIsTakenAtItsWord() {
        let preferences = EnergyDashboardPreferences(
            sources: electricity + [.home(EnergyHomeSource(statistic: "home", rateStatistic: "sensor.home"))]
        )
        #expect(EnergyLiveReading.homePower(preferences, entity: lookup([
            "sensor.grid": ("300", "W"), "sensor.home": ("1.1", "kW"),
        ])) == 1100)
        #expect(EnergyLiveReading.homePower(preferences, entity: lookup([
            "sensor.grid": ("300", "W"), "sensor.home": ("unavailable", "kW"),
        ])) == 300)
    }

    @Test func flowsAreInTheUnitOfTheFirstMeterThatReads() throws {
        let preferences = EnergyDashboardPreferences(sources: ["a", "b", "c", "d"].map {
            .water(EnergyResourceSource(statistic: $0, rateStatistic: "sensor.\($0)"))
        } + [.gas(EnergyResourceSource(statistic: "gas", rateStatistic: "sensor.gas"))])
        let total = try #require(EnergyLiveReading.totalFlow(.water, preferences, entity: lookup([
            "sensor.a": ("unknown", "L/min"), "sensor.b": ("2", "L/min"), "sensor.c": ("0.6", "m³/h"),
            "sensor.d": ("-4", "L/min"), "sensor.gas": ("7", "m³/h"),
        ])))
        #expect(abs(total.value - 12) < 1e-9)
        #expect(total.unit == "L/min")
        // A unit it does not know is added as it is.
        #expect(EnergyLiveReading.totalFlow(.water, preferences, entity: lookup([
            "sensor.a": ("2", "L/min"), "sensor.b": ("3", "buckets"),
        ]))?.value == 5)
        #expect(EnergyLiveReading.totalFlow(.gas, preferences, entity: { _ in nil }) == nil)
        #expect(EnergyLiveReading.totalFlow(.water, preferences, entity: lookup(["sensor.a": ("2", nil)])) == nil)
    }

    @Test func thePowerProfileAsksForTheMeansOfTheLiveMeters() throws {
        let start = Date(timeIntervalSince1970: 0)
        func request(days: Double, _ sources: [EnergySource]) -> DashboardStatisticsRequest? {
            .power(
                of: EnergyDashboardPreferences(sources: sources),
                over: EnergyDateRange(start: start, end: start.addingTimeInterval(days * 86400))
            )
        }
        let day = try #require(request(days: 1, electricity))
        #expect(day.statisticIds == ["sensor.grid", "sensor.solar", "sensor.battery"])
        #expect(day.types == [.mean])
        #expect(day.units == ["power": "kW"])
        #expect(day.period == .fiveMinutes)
        #expect(request(days: 30, electricity)?.period == .hour)
        #expect(request(days: 365, electricity)?.period == .day)
        #expect(request(days: 1, [.solar(EnergySolarSource(statistic: "solar"))]) == nil)
    }

    @Test func devicesArePutTogetherByWhereTheRegistriesSayTheyAre() {
        let hass = HomeAssistantSnapshot(
            entities: [DashboardEntityRegistryEntry(entityId: "sensor.oven", areaId: "kitchen")],
            areas: [DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "ground")],
            floors: [DashboardFloor(floorId: "ground", name: "Ground floor", level: 0)]
        )
        let grouping = EnergySankeyGrouping(byFloor: true, byArea: false, hass: hass)
        #expect(grouping.byFloor)
        #expect(!grouping.byArea)
        #expect(grouping.place("sensor.oven").area?.name == "Kitchen")
        #expect(grouping.place("sensor.oven").floor?.name == "Ground floor")
        #expect(grouping.place("sensor.lamp").area == nil)
    }
}
