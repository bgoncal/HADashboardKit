import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The LoRaWAN network's map (`lorawan_topology.ts`), and how a list draws it.
struct LoRaWANTopologyTests {
    private static let farm = LoRaWANConnection(id: "farm", domain: "chirpstack", title: "Farm")
    private static let empty = LoRaWANConnection(id: "empty", domain: "chirpstack", title: "Boat")
    private static let trough = LoRaWANDevice(
        devEUI: "01",
        ownName: "Trough",
        model: "LDDS75",
        connection: farm,
        receptions: [
            LoRaWANReception(gatewayId: "barn", rssi: -80, snr: 9),
            LoRaWANReception(gatewayId: "silo", rssi: -110, snr: -2),
        ]
    )
    private static let gate = LoRaWANDevice(
        devEUI: "02",
        ownName: "Gate",
        connection: farm,
        receptions: [LoRaWANReception(gatewayId: "barn", rssi: -91)]
    )
    private static let pump = LoRaWANDevice(
        devEUI: "03",
        ownName: "Pump",
        connection: farm,
        receptions: [LoRaWANReception(gatewayId: "")]
    )

    private let topology = LoRaWANTopology(LoRaWANNetwork(
        devices: [trough, gate, pump],
        connections: [farm, empty]
    ))

    @Test func theNodesAndLinesAreTheFrontends() {
        #expect(topology.nodes.map(\.id) == [
            "connection:farm", "connection:empty", "device:farm:01", "gateway:farm:barn", "gateway:farm:silo",
            "device:farm:02", "device:farm:03",
        ])
        #expect(topology.nodes.map(\.name) == ["Farm", "Boat", "Trough", "barn", "silo", "Gate", "Pump"])
        #expect(topology.links == [
            LoRaWANTopologyLink(source: "connection:farm", target: "gateway:farm:barn", kind: .membership),
            LoRaWANTopologyLink(
                source: "gateway:farm:barn", target: "device:farm:01", kind: .reception,
                reception: LoRaWANReception(gatewayId: "barn", rssi: -80, snr: 9)
            ),
            LoRaWANTopologyLink(source: "connection:farm", target: "gateway:farm:silo", kind: .membership),
            LoRaWANTopologyLink(
                source: "gateway:farm:silo", target: "device:farm:01", kind: .reception,
                reception: LoRaWANReception(gatewayId: "silo", rssi: -110, snr: -2)
            ),
            LoRaWANTopologyLink(
                source: "gateway:farm:barn", target: "device:farm:02", kind: .reception,
                reception: LoRaWANReception(gatewayId: "barn", rssi: -91)
            ),
            LoRaWANTopologyLink(source: "connection:farm", target: "device:farm:03", kind: .unobserved),
        ])
        #expect(LoRaWANTopology(LoRaWANNetwork()).nodes.isEmpty)
    }

    @Test func aDeviceIsListedUnderEveryGatewayThatHeardIt() {
        let branches = topology.branches()
        #expect(branches.map(\.id) == [
            "connection:farm", "gateway:farm:barn", "gateway:farm:silo", "connection:empty",
        ])
        #expect(branches.map { $0.leaves.map(\.device.name) } == [["Pump"], ["Trough", "Gate"], ["Trough"], []])
        #expect(branches[1].leaves[0].reception?.rssi == -80)
        #expect(branches[0].leaves[0].reception == nil)
    }

    @Test func theSearchKeepsWhatItFindsAndWhereItIs() {
        func found(_ search: String) -> [String: [String]] {
            Dictionary(uniqueKeysWithValues: topology.branches(matching: search).map {
                ($0.node.name, $0.leaves.map(\.device.name))
            })
        }
        #expect(found("gate") == ["barn": ["Trough", "Gate"], "silo": ["Trough"]])
        #expect(found("ldds") == ["barn": ["Trough"], "silo": ["Trough"]])
        #expect(found("Boat") == ["Boat": []])
        #expect(found("  ").count == 4)
        #expect(found("tractor").isEmpty)
    }
}
