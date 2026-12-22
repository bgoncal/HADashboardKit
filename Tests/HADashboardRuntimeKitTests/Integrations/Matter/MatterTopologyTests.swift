import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The Matter network's topology, and what a device is offered.
struct MatterTopologyTests {
    private static let topology: HADashboardValue = [
        "collected_at": 1_797_000_000,
        "nodes": [
            ["id": "br1", "kind": "border_router", "network_type": "thread", "host_name": "", "vendor_name": "Apple",
             "model_name": "HomePod mini"],
            ["id": "ap1", "kind": "wifi_ap", "network_type": "wifi", "ssid": "Home", "network_name": "aa:bb"],
            ["id": "x1", "kind": "thread_unknown", "network_type": "thread"],
            ["id": "n1", "kind": "node", "network_type": "thread", "node_id": 1, "ha_device_id": "d1",
             "role": "router", "available": true],
            ["id": "n2", "kind": "node", "network_type": "thread", "node_id": 2, "ha_device_id": "d2",
             "role": "sleepy_end_device", "available": false],
            ["id": "n3", "kind": "node", "network_type": "wifi", "node_id": 3, "ha_device_id": "d3",
             "available": true, "is_bridge": true],
            ["id": "n4", "kind": "node", "network_type": "wifi", "node_id": 4, "ha_device_id": "other",
             "available": false],
        ],
        "connections": [
            ["source": "n1", "target": "br1", "network": "thread", "strength": "strong",
             "source_to_target": ["strength": "strong", "lqi": 3, "rssi": -52], "via_route_table": false],
            ["source": "n2", "target": "n1", "network": "thread", "strength": "weak", "via_route_table": true],
            ["source": "n3", "target": "ap1", "network": "wifi", "strength": "made_up"],
            ["source": "n3", "target": "gone", "network": "wifi", "strength": "none"],
        ],
    ]

    @Test func theTopologyIsRead() {
        let topology = MatterNetworkTopology(value: Self.topology)
        #expect(topology.collectedAt == 1_797_000_000)
        #expect(topology.nodes.count == 7)
        #expect(topology.connections.count == 4)
        #expect(topology.connections[0].lqi == 3)
        #expect(topology.connections[0].rssi == -52)
        #expect(topology.connections[1].isViaRouteTable)
        #expect(topology.connections[2].strength == .unknown)
        #expect(MatterNetworkTopology(value: [:]).nodes.isEmpty)
    }

    @Test func aNodeIsDrawnAsWhatTheFrontendDecides() {
        let topology = MatterNetworkTopology(value: Self.topology)
        #expect(topology.nodes.map(\.category) == [
            .borderRouter, .wifiAccessPoint, .unknown, .router, .offline, .bridge, .offline,
        ])
        #expect(topology.nodes.map(\.ownName) == ["Apple HomePod mini", "Home", nil, nil, nil, nil, nil])
    }

    @Test func onlyThePanelsOwnDevicesCountAsOffline() {
        let topology = MatterNetworkTopology(value: Self.topology)
        #expect(topology.offlineCount(among: ["d1", "d2", "d3"]) == 1)
        #expect(topology.offlineCount(among: ["d1", "d2", "d3", "other"]) == 2)
        #expect(topology.offlineCount(among: []) == 0)
    }

    @Test func aNodesNeighboursAreAtTheOtherEndOfItsLinks() {
        let topology = MatterNetworkTopology(value: Self.topology)
        #expect(topology.neighbours(of: topology.nodes[3]).map(\.node.id) == ["br1", "n2"])
        // A link to a node the topology does not list is left out.
        #expect(topology.neighbours(of: topology.nodes[5]).map(\.node.id) == ["ap1"])
    }

    @Test func aBridgedDeviceIsOfferedNothing() {
        #expect(MatterDeviceAction.actions(
            isBridged: true,
            diagnostics: MatterNodeDiagnostics(nodeId: 1, isAvailable: true),
            isThreadLoaded: true,
            hasLock: true
        ).isEmpty)
    }

    @Test func aDeviceIsOfferedWhatItsNodeAllows() {
        #expect(MatterDeviceAction.actions(isBridged: false, diagnostics: nil, isThreadLoaded: true, hasLock: true)
            == [.ping])
        let online = MatterNodeDiagnostics(nodeId: 1, networkType: .thread, isAvailable: true)
        #expect(MatterDeviceAction.actions(isBridged: false, diagnostics: online, isThreadLoaded: true, hasLock: true)
            == [.openCommissioningWindow, .manageFabrics, .reinterview, .viewThreadNetwork, .manageLock, .ping])
        #expect(MatterDeviceAction.actions(isBridged: false, diagnostics: online, isThreadLoaded: false, hasLock: false)
            == [.openCommissioningWindow, .manageFabrics, .reinterview, .ping])
        let offline = MatterNodeDiagnostics(nodeId: 1, networkType: .wifi, isAvailable: false)
        #expect(MatterDeviceAction.actions(isBridged: false, diagnostics: offline, isThreadLoaded: true, hasLock: true)
            == [.manageLock, .ping])
    }

    @Test func theSystemsSheetIsHandedThePreferredNetworksCredentials() {
        let datasets = [
            ThreadDataset(datasetId: "a", extendedPanId: "1111"),
            ThreadDataset(
                datasetId: "b",
                extendedPanId: "2222",
                preferredBorderAgentId: "agent",
                preferredExtendedAddress: "aabb",
                isPreferred: true
            ),
        ]
        #expect(MatterExternalCommissioning.payload(datasets: datasets) { $0.datasetId == "b" ? "0e08" : nil } == [
            "active_operational_dataset": "0e08", "border_agent_id": "agent", "mac_extended_address": "aabb",
            "extended_pan_id": "2222",
        ])
        #expect(MatterExternalCommissioning.payload(datasets: [datasets[0]]) { _ in "0e08" } == nil)
        #expect(MatterExternalCommissioning.payload(datasets: datasets) { _ in nil } == nil)
    }

    @Test func aNewDeviceIsToldByANodeNoDeviceHadBefore() throws {
        let devices: [HADashboardValue] = [
            ["id": "d1", "identifiers": [["matter", "deviceid_A-1-MatterNodeDevice"], ["matter", "serial_1"]]],
            ["id": "d2", "identifiers": [["hue", "deviceid_B"]]],
            ["id": "d3", "identifiers": [["matter", "deviceid_C-3-MatterNodeDevice"]]],
        ]
        #expect(MatterExternalCommissioning.nodeIdentifiers(ofDevice: devices[0]) == ["deviceid_A-1-MatterNodeDevice"])
        #expect(MatterExternalCommissioning.nodeIdentifiers(ofDevice: devices[1]).isEmpty)
        #expect(MatterExternalCommissioning.newDevice(
            in: devices,
            knownNodes: ["deviceid_A-1-MatterNodeDevice", "deviceid_C-3-MatterNodeDevice"],
            knownDevices: ["d1", "d2", "d3"]
        ) == nil)
        let added = try #require(MatterExternalCommissioning.newDevice(
            in: devices,
            knownNodes: ["deviceid_A-1-MatterNodeDevice"],
            knownDevices: ["d1", "d2"]
        ))
        #expect(added.id == "d3")
        #expect(!added.existed)
        // A node added again joins the device it was.
        let rejoined = try #require(MatterExternalCommissioning.newDevice(
            in: devices,
            knownNodes: ["deviceid_C-3-MatterNodeDevice"],
            knownDevices: ["d1", "d2", "d3"]
        ))
        #expect(rejoined.id == "d1")
        #expect(rejoined.existed)
    }
}
