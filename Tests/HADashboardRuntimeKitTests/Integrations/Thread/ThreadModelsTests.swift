import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The Thread panel's networks, routers and border routers.
struct ThreadModelsTests {
    private static let datasets: HADashboardValue = ["datasets": [
        [
            "channel": 15, "created": "2026-11-02T10:00:00+00:00", "dataset_id": "01PREF",
            "extended_pan_id": "1111111122222222", "network_name": "ha-thread-1a2b", "pan_id": "1A2B",
            "preferred_border_agent_id": "agent1", "preferred_extended_address": "aaaa000000000001",
            "preferred": true, "source": "Open Thread Border Router",
        ],
        [
            "channel": 25, "created": "2026-10-01T10:00:00+00:00", "dataset_id": "01APPLE",
            "extended_pan_id": "3333333344444444", "network_name": "MyHome", "pan_id": "3C4D",
            "preferred_border_agent_id": .null, "preferred_extended_address": .null, "preferred": false,
            "source": "manual",
        ],
        [
            "channel": .null, "created": "2026-09-01T10:00:00+00:00", "dataset_id": "01OLD",
            "extended_pan_id": "5555555566666666", "network_name": .null, "pan_id": .null, "preferred": false,
            "source": "manual",
        ],
    ]]

    private static func router(_ key: String, panId: String, name: String, network: String?) -> HADashboardValue {
        ["key": .string(key), "type": "router_discovered", "data": [
            "instance_name": .string(name), "addresses": ["192.0.2.10"], "border_agent_id": .string("agent-\(key)"),
            "brand": "apple", "extended_address": .string(key), "extended_pan_id": .string(panId),
            "model_name": "HomePod mini", "network_name": network.map(HADashboardValue.string) ?? .null,
            "server": .string("\(key).local."), "thread_version": "1.3.0", "unconfigured": .null,
            "vendor_name": "Apple Inc.",
        ]]
    }

    @Test func theDatasetsAreRead() {
        let datasets = ThreadDataset.list(from: Self.datasets)
        #expect(datasets.map(\.datasetId) == ["01PREF", "01APPLE", "01OLD"])
        #expect(datasets[0].isPreferred)
        #expect(datasets[0].channel == 15)
        #expect(datasets[0].panId == "1A2B")
        #expect(datasets[0].hasPreferredRouter)
        #expect(!datasets[1].hasPreferredRouter)
        #expect(datasets.map(\.displayName) == ["ha-thread-1a2b", "MyHome", "5555555566666666"])
        #expect(ThreadDataset.list(from: [:]).isEmpty)
    }

    @Test func thePhonesKeychainIsHandedThePreferredRouter() {
        let datasets = ThreadDataset.list(from: Self.datasets)
        #expect(datasets[0].keychainPayload(tlv: "0e08") == [
            "mac_extended_address": "aaaa000000000001", "border_agent_id": "agent1",
            "active_operational_dataset": "0e08", "extended_pan_id": "1111111122222222",
        ])
    }

    @Test func routersComeAndGo() {
        #expect(ThreadRouterDiscoveryEventType.allCases.map(\.rawValue) == [
            "router_discovered", "router_removed", "unknown",
        ])
        var discovery = ThreadRouterDiscovery()
        discovery.process(Self.router("a", panId: "1", name: "Living room", network: "ha"))
        discovery.process(Self.router("b", panId: "1", name: "Kitchen", network: "ha"))
        #expect(discovery.routers.map(\.instanceName) == ["Living room", "Kitchen"])
        // Found again under the same key: replaced where it was.
        discovery.process(Self.router("a", panId: "1", name: "Lounge", network: "ha"))
        #expect(discovery.routers.map(\.instanceName) == ["Lounge", "Kitchen"])
        discovery.process(["key": "a", "type": "router_removed"])
        #expect(discovery.routers.map(\.instanceName) == ["Kitchen"])
        discovery.process(["key": "b", "type": "made_up"])
        discovery.process(["type": "router_removed"])
        #expect(discovery.routers.count == 1)
        #expect(discovery.routers[0].brand == "apple")
        #expect(discovery.routers[0].borderAgentId == "agent-b")
    }

    @Test func aRouterIsCalledByItsInstanceThenModelThenHost() {
        var router = ThreadRouter(instanceName: "Lounge", extendedAddress: "a", extendedPanId: "1")
        router.modelName = "HomePod"
        router.server = "lounge.local."
        #expect(router.displayName == "Lounge")
        router.instanceName = ""
        #expect(router.displayName == "HomePod")
        router.modelName = nil
        #expect(router.displayName == "lounge")
        router.server = nil
        #expect(router.displayName == "")
    }

    @Test func networksAreGroupedAroundThePreferredOne() {
        var discovery = ThreadRouterDiscovery()
        discovery.process(Self.router("r1", panId: "1111111122222222", name: "Yellow", network: "ha-thread-1a2b"))
        discovery.process(Self.router("r2", panId: "7777777788888888", name: "Nest Hub", network: "NEST-PAN"))
        discovery.process(Self.router("r3", panId: "3333333344444444", name: "HomePod", network: "MyHome"))
        discovery.process(Self.router("r4", panId: "3333333344444444", name: "Apple TV", network: "MyHome"))
        let grouped = ThreadNetwork.group(routers: discovery.routers, datasets: ThreadDataset.list(from: Self.datasets))
        #expect(grouped.preferred?.name == "ha-thread-1a2b")
        #expect(grouped.preferred?.routers.map(\.instanceName) == ["Yellow"])
        #expect(grouped.preferred?.dataset?.datasetId == "01PREF")
        // A dataset without a name sorts first, as an empty name does.
        #expect(grouped.others.map(\.name) == ["", "MyHome", "NEST-PAN"])
        #expect(grouped.others.map { $0.routers.count } == [0, 2, 1])
        #expect(grouped.others.map { $0.dataset?.datasetId } == ["01OLD", "01APPLE", nil])
        #expect(grouped.others.map(\.canDeleteDataset) == [true, false, false])
        #expect(grouped.preferred?.canDeleteDataset == false)
    }

    @Test func withoutAPreferredDatasetThereIsNoPreferredNetwork() {
        let grouped = ThreadNetwork.group(routers: [], datasets: [
            ThreadDataset(datasetId: "a", extendedPanId: "1", networkName: "b"),
            ThreadDataset(datasetId: "b", extendedPanId: "", networkName: "left out"),
            ThreadDataset(datasetId: "c", extendedPanId: "2", networkName: "A"),
        ])
        #expect(grouped.preferred == nil)
        #expect(grouped.others.map(\.name) == ["A", "b"])
    }

    @Test func theBorderRouterOfANetworkIsItsPreferredOneFirst() {
        let routers = OTBRInfo.dictionary(from: [
            "aaaa000000000001": [
                "active_dataset_tlvs": "0e080000", "border_agent_id": "agent1", "channel": 15,
                "extended_address": "aaaa000000000001", "extended_pan_id": "1111111122222222",
                "url": "http://core-openthread-border-router:8081",
            ],
            "aaaa000000000000": ["extended_address": "aaaa000000000000", "extended_pan_id": "1111111122222222"],
            "bbbb000000000002": ["extended_pan_id": "3333333344444444", "channel": .null],
        ])
        #expect(routers.count == 3)
        #expect(routers["bbbb000000000002"]?.extendedAddress == "bbbb000000000002")
        let datasets = ThreadDataset.list(from: Self.datasets)
        #expect(OTBRInfo.find(in: routers, for: datasets[0])?.url == "http://core-openthread-border-router:8081")
        #expect(OTBRInfo.find(in: routers, for: datasets[1])?.extendedAddress == "bbbb000000000002")
        #expect(OTBRInfo.find(in: routers, for: datasets[2]) == nil)
        #expect(OTBRInfo.find(in: nil, for: datasets[0]) == nil)
        // The preferred router is on another network: any router on the dataset's, the lowest address first.
        var moved = datasets[0]
        moved.preferredExtendedAddress = "bbbb000000000002"
        #expect(OTBRInfo.find(in: routers, for: moved)?.extendedAddress == "aaaa000000000000")
    }

    @Test func aChannelIsBetweenElevenAndTwentySix() {
        #expect(OTBRInfo.channels == 11 ... 26)
        #expect(OTBRInfo.channel(from: "15") == 15)
        #expect(OTBRInfo.channel(from: " 26 ") == 26)
        #expect(OTBRInfo.channel(from: "10") == nil)
        #expect(OTBRInfo.channel(from: "27") == nil)
        #expect(OTBRInfo.channel(from: "abc") == nil)
        #expect(OTBRInfo.channel(from: "") == nil)
        #expect(OTBRInfo.channelChangeMinutes(from: ["delay": 300]) == 5)
        #expect(OTBRInfo.channelChangeMinutes(from: ["delay": 119]) == 1)
        #expect(OTBRInfo.channelChangeMinutes(from: [:]) == 0)
    }
}
