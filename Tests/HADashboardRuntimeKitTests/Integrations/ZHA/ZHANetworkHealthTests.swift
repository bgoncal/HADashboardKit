import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The rules of the network health page (`network-health.ts`).
struct ZHANetworkHealthTests {
    private let coordinator = ZHADevice(
        ieee: "c", name: "Coordinator", lqi: 255, deviceType: .coordinator, isActiveCoordinator: true,
        neighbors: [ZHANeighbor(ieee: "r", lqi: "40"), ZHANeighbor(ieee: "e", lqi: "10", relationship: "Child")]
    )
    private let router = ZHADevice(
        ieee: "r", name: "Plug", lqi: 20, entities: [ZHAEntityReference(entityId: "switch.plug")],
        deviceRegistryId: "dr", powerSource: "Mains", deviceType: .router,
        neighbors: [ZHANeighbor(ieee: "e", lqi: "90", relationship: "Previous_Child")]
    )
    private let endDevice = ZHADevice(
        ieee: "e", name: "Sensor", lqi: 200, entities: [ZHAEntityReference(entityId: "sensor.t")],
        deviceRegistryId: "de", powerSource: "Battery or Unknown", deviceType: .endDevice
    )
    private let offline = ZHADevice(ieee: "o", name: "Gone", isAvailable: false, lqi: 250, deviceRegistryId: "do")
    private let silent = ZHADevice(ieee: "s", name: "Silent", deviceRegistryId: "ds")

    private var health: ZHANetworkHealth {
        ZHANetworkHealth(devices: [coordinator, router, endDevice, offline, silent])
    }

    @Test func theCoordinatorIsNotReportedOn() {
        #expect(health.devices.map(\.ieee) == ["r", "e", "o", "s"])
    }

    @Test func anEndDeviceTakesItsParentsEntryAndARouterTheBestOne() {
        #expect(health.links == ["r": 40, "e": 10])
        #expect(health.linkQuality(of: endDevice) == 10)
        #expect(health.linkQuality(of: router) == 40)
        #expect(health.linkQuality(of: silent) == nil)
        #expect(health.parents == ["e": "Coordinator"])
    }

    @Test func theBandsFollowTheThresholds() {
        #expect(health.band(of: router) == .fair)
        #expect(health.band(of: endDevice) == .weak)
        #expect(health.band(of: offline) == .offline)
        #expect(health.band(of: silent) == .unknown)
        #expect(health.bandCounts == [.fair: 1, .weak: 1, .offline: 1, .unknown: 1])
        #expect(ZHANetworkHealth(devices: [ZHADevice(ieee: "x", name: "x", lqi: 60)]).bandCounts == [.strong: 1])
        #expect(ZHASignalBand.barBands == [.strong, .fair, .weak, .offline])
    }

    @Test func thePowerSourceReadsMainsOrBattery() {
        #expect(ZHANetworkHealth.isBatteryPowered(router) == false)
        #expect(ZHANetworkHealth.isBatteryPowered(endDevice) == true)
        #expect(ZHANetworkHealth.isBatteryPowered(silent) == nil)
    }

    @Test func theFindingsListWhatNeedsAttentionAndWhatIsWorthALook() {
        let found = health.findings(
            batteryLevel: { $0.ieee == "e" ? 12 : nil },
            isDisabled: { _ in false },
            hasRegisteredEntities: { $0.ieee == "o" }
        )
        #expect(found[.offline]?.map(\.ieee) == ["o"])
        #expect(found[.setupUnfinished]?.map(\.ieee) == ["s"])
        #expect(found[.weakSignal]?.map(\.ieee) == ["e"])
        #expect(found[.lowBattery]?.map(\.ieee) == ["e"])
        #expect(ZHANetworkHealth.attentionCount(found) == 2)
        #expect(ZHAHealthFinding.needsAttention == [.offline, .setupUnfinished])
        #expect(ZHAHealthFinding.worthALook == [.weakSignal, .lowBattery])
    }

    @Test func aDisabledDeviceIsNotReportedOnAndOneCountsOnce() {
        let found = health.findings(
            batteryLevel: { _ in nil },
            isDisabled: { $0.ieee == "s" },
            hasRegisteredEntities: { _ in false }
        )
        // Offline and without entities: listed under both, counted once.
        #expect(found[.offline]?.map(\.ieee) == ["o"])
        #expect(found[.setupUnfinished]?.map(\.ieee) == ["o"])
        #expect(ZHANetworkHealth.attentionCount(found) == 1)
    }
}
