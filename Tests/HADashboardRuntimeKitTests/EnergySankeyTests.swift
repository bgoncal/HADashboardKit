import Foundation
@testable import HADashboardRuntimeKit
import HADashboardStrategiesKit
import Testing

/// The flow diagrams: which nodes there are, in which column, and how much goes from one to the next.
struct EnergySankeyTests {
    private let ground = DashboardFloor(floorId: "ground", name: "Ground floor", level: 0)
    private let first = DashboardFloor(floorId: "first", name: "First floor", level: 1)
    private let kitchen = DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "ground")
    private let office = DashboardArea(areaId: "office", name: "Office", floorId: "first")
    private let garage = DashboardArea(areaId: "garage", name: "Garage")

    private func grouping(byFloor: Bool, byArea: Bool) -> EnergySankeyGrouping {
        EnergySankeyGrouping(byFloor: byFloor, byArea: byArea) { id in
            switch id {
            case "oven", "fridge": (kitchen, ground)
            case "desk": (office, first)
            case "car": (garage, nil)
            default: (nil, nil)
            }
        }
    }

    private func ids(_ sankey: EnergySankey) -> [[String]] {
        sankey.columns.map { $0.map(\.id) }
    }

    private func value(_ sankey: EnergySankey, _ source: String, _ target: String) -> Double? {
        sankey.links.first { $0.source == source && $0.target == target }?.value
    }

    private func close(_ lhs: Double?, _ rhs: Double) -> Bool {
        lhs.map { abs($0 - rhs) < 1e-9 } ?? false
    }

    // MARK: - Electricity

    @Test func electricityGoesFromItsSourcesToTheHomeAndBack() {
        let sankey = EnergySankey.energy(
            preferences: EnergyFixtures.gridSolarBattery,
            changes: EnergyFixtures.gridSolarBatteryChanges
        )
        #expect(ids(sankey) == [["battery", "grid", "solar"], ["home", "battery_in", "grid_return"], ["untracked"]])
        #expect(close(sankey.node("grid")?.value, 3.3))
        #expect(close(sankey.node("solar")?.value, 4))
        #expect(sankey.node("home")?.label == .locationName)
        #expect(sankey.node("grid_return")?.tint == .category(.gridReturn))
        // Nothing leaves a node that did not come into it.
        for node in sankey.columns.joined() {
            let out = sankey.links.filter { $0.source == node.id }.reduce(0) { $0 + $1.value }
            let into = sankey.links.filter { $0.target == node.id }.reduce(0) { $0 + $1.value }
            #expect(out <= node.value + 1e-9)
            #expect(into <= node.value + 1e-9)
        }
    }

    @Test func aHomeThatUsedNothingHasNoDiagram() {
        let sankey = EnergySankey.energy(
            preferences: EnergyFixtures.gridSolarBattery,
            changes: EnergyChanges(byStatistic: [:])
        )
        #expect(sankey.isEmpty)
        #expect(sankey.links.isEmpty)
    }

    private let devices = EnergyDashboardPreferences(
        sources: [.grid(EnergyGridSource(importStatistic: "grid"))],
        devices: [
            .init(statistic: "car"),
            .init(statistic: "oven", name: "Oven"),
            .init(statistic: "desk"),
            .init(statistic: "fridge", includedIn: "plug"),
            .init(statistic: "plug"),
            .init(statistic: "clock"),
        ]
    )

    private let deviceChanges = EnergyFixtures.changes([
        "grid": [10], "car": [3], "oven": [2], "desk": [1], "fridge": [0.5], "plug": [0.8], "clock": [0.001],
    ])

    @Test func devicesAreUnderTheirFloorAndArea() {
        let sankey = EnergySankey.energy(
            preferences: devices,
            changes: deviceChanges,
            grouping: grouping(byFloor: true, byArea: true)
        )
        #expect(ids(sankey)[2] == ["floor_first", "floor_ground"])
        #expect(ids(sankey)[3] == ["area_office", "area_kitchen", "area_garage"])
        #expect(value(sankey, "home", "area_garage") == 3)
        #expect(value(sankey, "floor_ground", "area_kitchen") == 2)
        #expect(value(sankey, "area_kitchen", "oven") == 2)
        // What is in no area is straight under the home.
        #expect(value(sankey, "home", "plug") == 0.8)
        // One that is part of another is after it, and not counted again.
        #expect(value(sankey, "plug", "fridge") == 0.5)
        #expect(ids(sankey).last?.contains("fridge") == true)
        #expect(close(sankey.node("untracked")?.value, 10 - 3 - 2 - 1 - 0.8))
        // Too little to draw.
        #expect(sankey.node("clock") == nil)
        #expect(sankey.node("oven")?.tint == .palette(1))
    }

    @Test func devicesAreGroupedAsTheCardAsks() {
        let byArea = EnergySankey.energy(
            preferences: devices,
            changes: deviceChanges,
            grouping: grouping(byFloor: false, byArea: true)
        )
        #expect(byArea.node("floor_ground") == nil)
        #expect(value(byArea, "home", "area_kitchen") == 2)
        let byFloor = EnergySankey.energy(
            preferences: devices,
            changes: deviceChanges,
            grouping: grouping(byFloor: true, byArea: false)
        )
        #expect(byFloor.node("area_kitchen") == nil)
        #expect(value(byFloor, "floor_ground", "oven") == 2)
        let flat = EnergySankey.energy(preferences: devices, changes: deviceChanges)
        #expect(value(flat, "home", "oven") == 2)
        #expect(flat.columns.count == 4)
    }

    @Test func aCardGroupsUnlessItSaysOtherwise() {
        let hass = HomeAssistantSnapshot(
            entities: [DashboardEntityRegistryEntry(entityId: "sensor.oven", areaId: "kitchen")],
            areas: [kitchen],
            floors: [ground]
        )
        let plain = EnergySankeyGrouping(options: HADashboardEnergyCardOptions(value: [:]), hass: hass)
        #expect(plain.byArea)
        #expect(plain.byFloor)
        #expect(plain.place("sensor.oven").area == kitchen)
        #expect(plain.place("sensor.oven").floor == ground)
        #expect(plain.place("sensor.unknown").area == nil)
        let ungrouped = EnergySankeyGrouping(
            options: HADashboardEnergyCardOptions(value: ["group_by_area": false, "group_by_floor": false]),
            hass: hass
        )
        #expect(!ungrouped.byArea)
        #expect(!ungrouped.byFloor)
    }

    // MARK: - Water and gas

    @Test func waterGoesFromItsMetersToTheHome() {
        let preferences = EnergyDashboardPreferences(
            sources: [
                .water(EnergyResourceSource(statistic: "town", name: "Town")),
                .water(EnergyResourceSource(statistic: "well")),
                .gas(EnergyResourceSource(statistic: "gas")),
            ],
            waterDevices: [.init(statistic: "shower"), .init(statistic: "tap", includedIn: "shower")],
            gasDevices: [.init(statistic: "boiler")]
        )
        let changes = EnergyFixtures.changes([
            "town": [100], "well": [0], "shower": [60], "tap": [10], "gas": [1], "boiler": [2],
        ])
        let water = EnergySankey.resource(.water, preferences: preferences, changes: changes)
        #expect(ids(water).first == ["source-town"])
        #expect(water.node("home")?.value == 100)
        #expect(water.node("untracked")?.value == 40)
        #expect(water.node("source-town")?.label == .name("Town"))
        // The devices say more than the meter did.
        let gas = EnergySankey.resource(.gas, preferences: preferences, changes: changes)
        #expect(gas.node("home")?.value == 2)
        #expect(gas.node("source-gas")?.tint == .category(.gas))
        #expect(gas.node("untracked") == nil)
    }

    // MARK: - Now

    private let live = EnergyDashboardPreferences(
        sources: [
            .grid(EnergyGridSource(importStatistic: "grid", rateStatistic: "grid.w")),
            .solar(EnergySolarSource(statistic: "solar", rateStatistic: "solar.w")),
            .battery(EnergyBatterySource(chargeStatistic: "in", dischargeStatistic: "out", rateStatistic: "battery.w")),
        ],
        devices: [
            .init(statistic: "oven", rateStatistic: "oven.w"),
            .init(statistic: "grill", rateStatistic: "grill.w", includedIn: "plug"),
            .init(statistic: "plug", includedIn: "oven"),
            .init(statistic: "led", rateStatistic: "led.w"),
            .init(statistic: "clock", rateStatistic: "clock.w"),
        ]
    )

    @Test func powerIsReadFromTheLiveMeters() {
        let readings = [
            "grid.w": -500.0, "solar.w": 3000, "battery.w": -1000, "oven.w": 900, "grill.w": 300, "led.w": 0.5,
            "clock.w": 0.4,
        ]
        let sankey = EnergySankey.power(preferences: live, reading: { readings[$0] })
        #expect(sankey.node("home")?.value == 1500)
        #expect(value(sankey, "solar", "battery_in") == 1000)
        #expect(value(sankey, "solar", "grid_return") == 500)
        #expect(sankey.node("grid") == nil)
        // The nearest device above it that is drawn.
        #expect(value(sankey, "oven.w", "grill.w") == 300)
        // Those that use next to nothing are put together.
        #expect(close(sankey.node("other_home")?.value, 0.9))
        #expect(sankey.node("other_home")?.label == nil)
        #expect(sankey.node("led.w") == nil)
        #expect(close(sankey.node("untracked")?.value, 1500 - 900 - 0.9))
    }

    @Test func oneSmallDeviceIsDrawnAsItself() {
        let sankey = EnergySankey.power(preferences: live, reading: { ["grid.w": 1000, "led.w": 0.5][$0] })
        #expect(sankey.node("led.w")?.value == 0.5)
        #expect(sankey.node("other_home") == nil)
    }

    @Test func aFlowWithOneMeterStartsAtIt() {
        let one = EnergyDashboardPreferences(
            sources: [.water(EnergyResourceSource(statistic: "water", rateStatistic: "water.f"))],
            waterDevices: [.init(statistic: "shower", rateStatistic: "shower.f")]
        )
        let sankey = EnergySankey.flow(.water, preferences: one, reading: { ["water.f": 12, "shower.f": 9][$0] })
        #expect(ids(sankey).first == ["water.f"])
        #expect(sankey.node("home") == nil)
        #expect(value(sankey, "water.f", "shower.f") == 9)
        #expect(sankey.node("untracked")?.value == 3)
        #expect(EnergySankey.flow(.water, preferences: one, reading: { _ in 0 }).isEmpty)
        #expect(EnergySankey.flow(.gas, preferences: one, reading: { _ in 1 }).isEmpty)
    }

    @Test func aFlowWithoutAMeterIsWhatItsDevicesUse() {
        let none = EnergyDashboardPreferences(sources: [], waterDevices: [
            .init(statistic: "shower", rateStatistic: "shower.f"),
            .init(statistic: "tap", rateStatistic: "tap.f", includedIn: "shower"),
        ])
        let sankey = EnergySankey.flow(.water, preferences: none, reading: { ["shower.f": 9, "tap.f": 4][$0] })
        #expect(sankey.node("home")?.value == 9)
        #expect(value(sankey, "home", "shower.f") == 9)
        #expect(value(sankey, "shower.f", "tap.f") == 4)
    }

    @Test func severalMetersMeetInTheHome() {
        let two = EnergyDashboardPreferences(sources: [
            .water(EnergyResourceSource(statistic: "a", rateStatistic: "a.f")),
            .water(EnergyResourceSource(statistic: "b", rateStatistic: "b.f")),
        ])
        let sankey = EnergySankey.flow(.water, preferences: two, reading: { ["a.f": 4, "b.f": 2][$0] })
        #expect(sankey.node("home")?.value == 6)
        #expect(value(sankey, "a.f", "home") == 4)
        #expect(value(sankey, "b.f", "home") == 2)
    }

    // MARK: - Order

    /// Each column is in the order of what leads to it, so that links cross no more than they must.
    @Test func aColumnFollowsTheOneBefore() {
        var draft = EnergySankeyDraft()
        func node(_ id: String, _ value: Double) -> EnergySankey.Node {
            EnergySankey.Node(id: id, label: .name(id), value: value, tint: .other)
        }
        draft.add(node("a", 1), place: 0)
        draft.add(node("b", 1), place: 0)
        draft.add(node("orphan", 1), place: 1)
        draft.add(node("under b", 1), place: 1)
        draft.add(node("under a", 1), place: 1)
        draft.add(node("nothing", 0), place: 2)
        draft.link("b", "under b")
        draft.link("a", "under a", 5)
        draft.link("a", "nothing")
        let sankey = draft.sankey
        #expect(ids(sankey) == [["a", "b"], ["under a", "under b", "orphan"]])
        // No more than there is.
        #expect(value(sankey, "a", "under a") == 1)
        #expect(sankey.links.count == 2)
    }
}
