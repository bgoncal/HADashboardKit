import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The LoRaWAN panel (`src/data/lorawan.ts`, `lorawan-config-panel`).
struct LoRaWANTests {
    private static let network: HADashboardValue = [
        "entry_id": "01TTN", "domain": "thethingsnetwork", "title": "Allotment",
        "configuration_url": "https://eu1.cloud.example/console",
    ]

    @Test func theMessagesAreSentAsTheFrontendSendsThem() {
        #expect(LoRaWANServerSubscription.devices.message.webSocketMessage == ["type": "lorawan/devices/subscribe"])
        #expect(LoRaWANServerRequest.registryDevices.message.webSocketMessage == [
            "type": "config/device_registry/list",
        ])
        #expect(LoRaWANServerRequest.configEntries.message.webSocketMessage == ["type": "config_entries/get"])
        #expect(!IntegrationsServerSubscription.lorawan(.devices).changesServer)
        #expect(!IntegrationsServerSubscription.lorawan(.devices).isDestructive)
        #expect(!IntegrationsServerRequest.lorawan(.configEntries).changesServer)
        #expect(!IntegrationsServerRequest.lorawan(.registryDevices).isDestructive)
    }

    @Test(arguments: [
        ("/config/lorawan", LoRaWANRoute.overview),
        ("/config/lorawan/connections", .connections),
        ("/config/lorawan/devices", .devices(connection: nil, isGroupedByConnection: false)),
        ("/config/lorawan/devices?connection=01TTN", .devices(connection: "01TTN", isGroupedByConnection: false)),
        ("/config/lorawan/devices?group=connection", .devices(connection: nil, isGroupedByConnection: true)),
        ("/config/lorawan/topology", .topology),
    ])
    func theAddressesAreReadAndWritten(address: String, route: LoRaWANRoute) {
        #expect(LoRaWANRoute(address: address) == route)
        #expect(IntegrationsRoute(address: address) == .lorawan(route))
        #expect(route.address == address)
    }

    @Test func otherAddressesOfThePages() {
        #expect(LoRaWANRoute(address: "/config/lorawan/overview") == .overview)
        #expect(LoRaWANRoute(address: "/config/lorawan/dashboard") == .overview)
        #expect(LoRaWANRoute(address: "/config/lorawan?config_entry=01TTN") == .overview)
        #expect(
            LoRaWANRoute(address: "/config/lorawan/devices?connection=")
                == .devices(connection: nil, isGroupedByConnection: false)
        )
        #expect(LoRaWANRoute(address: "/config/lorawan/gateways") == nil)
        #expect(LoRaWANRoute(address: "/config/zha") == nil)
    }

    @Test func theVocabulariesAreTheFrontends() {
        #expect(LoRaWANDeviceSupport.allCases.map(\.rawValue) == [
            "supported", "missing_identity", "integration_not_configured", "unsupported_model", "unknown",
        ])
        #expect(LoRaWANDeviceSupport(name: "firmware_too_old") == .unknown)
        #expect(LoRaWANDeviceSupport(name: nil) == .unknown)
        #expect(LoRaWANTopologyLinkKind.allCases.map(\.rawValue) == ["membership", "reception", "unobserved"])
    }

    @Test func theNetworkIsRead() throws {
        let network = LoRaWANNetwork(value: [
            "connections": [Self.network, ["title": "No entry"]],
            "devices": [
                [
                    "dev_eui": "70B3D57ED0051234", "name": "Greenhouse", "manufacturer": "Dragino",
                    "model": "LHT65", "application_id": "garden", "device_id": "greenhouse",
                    "connection": Self.network, "support": "supported",
                    "last_uplink": "2026-12-18T13:58:00.123456+00:00", "last_join": "2026-12-01T08:00:00+00:00",
                    "last_status": .null, "battery_level": 87.4, "external_power_source": false,
                    "downlink_margin": 12,
                    "receptions": [
                        ["gateway_id": "roof", "rssi": -97, "snr": 7.5],
                        ["gateway_id": "", "rssi": .null, "snr": .null],
                    ],
                ],
                ["dev_eui": "A84041", "connection": Self.network, "support": "later", "receptions": .null],
                ["dev_eui": "without a connection"],
            ],
        ])
        #expect(network.connections == [LoRaWANConnection(
            id: "01TTN",
            domain: "thethingsnetwork",
            title: "Allotment",
            configurationURL: URL(string: "https://eu1.cloud.example/console")
        )])
        #expect(
            network.connections[0].entryAddress
                == "/config/integrations/integration/thethingsnetwork#config_entry=01TTN"
        )
        #expect(network.devices.count == 2)
        let device = try #require(network.devices.first)
        #expect(device.id == "01TTN:70B3D57ED0051234")
        #expect(device.name == "Greenhouse")
        #expect(device.identity == "Dragino · LHT65")
        #expect(device.pageAddress == "/config/devices/device/greenhouse")
        #expect(device.lastUplink != nil)
        #expect(device.lastJoin == ISO8601DateFormatter().date(from: "2026-12-01T08:00:00Z"))
        #expect(device.lastStatus == nil)
        #expect(device.batteryLevel == 87.4)
        #expect(!device.hasExternalPower)
        #expect(device.downlinkMargin == 12)
        #expect(device.receptions.count == 2)
        let unknown = network.devices[1]
        #expect(unknown.support == .unknown)
        #expect(unknown.name == "A84041")
        #expect(unknown.identity == "A84041")
        #expect(unknown.pageAddress == nil)
        #expect(unknown.receptions.isEmpty)
        #expect(network.devices(of: "01TTN").count == 2)
        #expect(network.devices(of: "other").isEmpty)
        #expect(network.devices(of: nil).count == 2)
        #expect(LoRaWANNetwork(value: .null) == LoRaWANNetwork())
    }

    @Test func theStrongestReceptionHasTheHighestRSSI() {
        func strongest(_ receptions: [LoRaWANReception]) -> String? {
            LoRaWANDevice(
                devEUI: "1",
                connection: LoRaWANConnection(id: "a", domain: "a", title: "A"),
                receptions: receptions
            ).strongestReception?.gatewayId
        }
        #expect(strongest([]) == nil)
        #expect(strongest([LoRaWANReception(gatewayId: "a", snr: 9)]) == nil)
        #expect(strongest([
            LoRaWANReception(gatewayId: "none"), LoRaWANReception(gatewayId: "far", rssi: -110),
            LoRaWANReception(gatewayId: "near", rssi: -60), LoRaWANReception(gatewayId: "as near", rssi: -60),
        ]) == "near")
    }

    @Test func theFiguresAreWrittenWithTheirUnits() {
        #expect(LoRaWANSignalUnit.allCases.map(\.rawValue) == ["dBm", "dB"])
        #expect(LoRaWANSignalUnit.decibelMilliwatts.text(-97) == "-97 dBm")
        #expect(LoRaWANSignalUnit.decibels.text(7.5) == "7.5 dB")
        #expect(LoRaWANSignalUnit.decibels.text(nil) == "—")
    }

    @Test func connectionsOfTheSameTitleAreNumbered() {
        func labels(_ connections: [(String, String)]) -> [String: String] {
            LoRaWANNetwork(connections: connections.map {
                LoRaWANConnection(id: $0.0, domain: "chirpstack", title: $0.1)
            }).connectionLabels
        }
        #expect(labels([("a", "Home"), ("b", "Farm")]) == ["a": "Home", "b": "Farm"])
        #expect(labels([("b", "Home"), ("a", "Home"), ("c", "Home (1)")]) == [
            "a": "Home (2)", "b": "Home (3)", "c": "Home (1)",
        ])
        #expect(labels([]).isEmpty)
    }

    @Test func aDeviceWearsTheIconOfItsMainEntry() {
        let connection = LoRaWANConnection(id: "01TTN", domain: "thethingsnetwork", title: "Allotment")
        let domains = LoRaWANDeviceDomains(
            devices: [
                ConfigDevice(id: "greenhouse", configEntries: ["01TTN", "01D"], primaryConfigEntry: "01D"),
                ConfigDevice(id: "orphan", configEntries: ["01TTN"]),
            ],
            entries: ConfigEntry.list(from: [
                ["entry_id": "01D", "domain": "dragino", "title": "Dragino", "source": "user", "state": "loaded"],
            ])
        )
        #expect(domains[LoRaWANDevice(devEUI: "1", deviceId: "greenhouse", connection: connection)] == "dragino")
        #expect(domains[LoRaWANDevice(devEUI: "2", deviceId: "orphan", connection: connection)] == nil)
        #expect(domains[LoRaWANDevice(devEUI: "3", connection: connection)] == nil)
        #expect(LoRaWANDeviceDomains()[LoRaWANDevice(devEUI: "1", deviceId: "x", connection: connection)] == nil)
    }
}
