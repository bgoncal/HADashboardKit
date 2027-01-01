import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The Serial panel (`serial-config-dashboard`, `dialog-serial-port-info`, `src/data/usb.ts`).
struct SerialTests {
    private func port(_ fields: [String: HADashboardValue]) throws -> SerialPort {
        try #require(SerialPort(value: .object(["device": "/dev/ttyUSB0"].merging(fields) { $1 })))
    }

    @Test func theRequestIsSentAsTheFrontendSendsIt() {
        #expect(SerialServerRequest.ports.message.webSocketMessage == [
            "type": "usb/list_serial_ports", "include_usage": true,
        ])
        #expect(!IntegrationsServerRequest.serial(.ports).changesServer)
        #expect(!IntegrationsServerRequest.serial(.ports).isDestructive)
    }

    @Test func theAddressIsRead() {
        #expect(SerialRoute(address: "/config/serial") == .dashboard)
        #expect(SerialRoute(address: "/config/serial/dashboard") == .dashboard)
        #expect(IntegrationsRoute(address: "/config/serial?config_entry=01X") == .serial(.dashboard))
        #expect(SerialRoute.dashboard.address == "/config/serial")
        #expect(SerialRoute(address: "/config/serial/more") == nil)
    }

    @Test func theVocabulariesAreTheFrontends() {
        #expect(SerialPortConsumerKind.allCases.map(\.rawValue) == ["config_entry", "app", "unknown"])
        #expect(SerialPortConsumerKind(name: "script") == .unknown)
        #expect(SerialPortConsumerKind(name: nil) == .unknown)
        #expect(SerialPortType.allCases.map(\.rawValue) == [
            "serial_proxy", "integration", "usb", "embedded", "unnamed",
        ])
        #expect(SerialAppIntegration.allCases.map(\.rawValue) == ["core_openthread_border_router"])
        #expect(SerialAppIntegration.openThreadBorderRouter.domain == "thread")
        #expect(SerialPortField.allCases.map(\.rawValue) == [
            "device", "resolved_device", "description", "manufacturer", "interface_description",
            "interface_number", "serial_number", "vid", "pid", "bcd_device",
        ])
    }

    @Test func aPortIsRead() throws {
        let value: HADashboardValue = [
            "device": "/dev/serial/by-id/usb-Radio", "resolved_device": "/dev/ttyUSB0", "serial_number": "9A3F",
            "manufacturer": "Nabu Casa", "description": "SkyConnect v1.0", "interface_description": "Zigbee",
            "interface_num": 0, "vid": "10C4", "pid": "EA60", "bcd_device": 256,
            "matching_integrations": ["zha"], "present": true,
            "consumers": [[
                "kind": "config_entry", "title": "SkyConnect", "active": true, "domain": "zha",
                "config_entry_id": "01ZHA",
            ]],
            "discovery_flows": [["flow_id": "f1", "domain": "zwave_js"], ["domain": "broken"]],
        ]
        let port = try #require(SerialPort.list(from: [value, ["present": true]]).first)
        #expect(port.id == "/dev/serial/by-id/usb-Radio")
        #expect(port.value == value)
        #expect(port.matchingIntegrations == ["zha"])
        #expect(port.consumers == [SerialPortConsumer(
            kind: .configEntry,
            title: "SkyConnect",
            isActive: true,
            domain: "zha",
            configEntryId: "01ZHA"
        )])
        #expect(port.discoveryFlows == [SerialPortDiscoveryFlow(id: "f1", domain: "zwave_js")])
        #expect(SerialPortField.allCases.map { $0.value(of: port) } == [
            "/dev/serial/by-id/usb-Radio", "/dev/ttyUSB0", "SkyConnect v1.0", "Nabu Casa", "Zigbee", "0", "9A3F",
            "10C4", "EA60", "0100",
        ])
        #expect(SerialPort.list(from: .null).isEmpty)
    }

    @Test func theInformationLeavesOutWhatIsNotSaid() throws {
        let port = try port(["resolved_device": "/dev/ttyUSB0", "serial_number": "", "pid": .null])
        #expect(SerialPortField.allCases.filter { $0.value(of: port) != nil } == [.device])
    }

    @Test func theTypeIsReadFromTheAddressFirst() throws {
        #expect(try port(["device": "esphome-hass://01ESP/0", "vid": "10C4"]).type == .serialProxy)
        #expect(try port(["device": "socket://192.0.2.9:6638"]).type == .integration)
        #expect(try port(["pid": "EA60"]).type == .usb)
        #expect(try port(["description": "ttyAMA0"]).type == .embedded)
        #expect(try port(["manufacturer": "Raspberry Pi"]).type == .embedded)
        #expect(try port(["vid": "", "description": ""]).type == .unnamed)
    }

    @Test func thePortIsNamedAfterWhatSaysMost() throws {
        #expect(try port([:]).name == "/dev/ttyUSB0")
        #expect(try port(["description": "Stick"]).name == "Stick")
        #expect(try port(["manufacturer": "ITead"]).name == "ITead")
        #expect(try port(["description": "Stick", "manufacturer": "ITead"]).name == "Stick — ITead")
        #expect(try port(["description": "Stick", "interface_description": "Stick"]).name == "Stick")
        #expect(try port(["description": "Stick", "interface_description": "CLI"]).name == "CLI")
    }

    @Test func thePortsAreListedByWhetherTheyAreUsed() throws {
        let used: HADashboardValue = [["kind": "app", "title": "A", "active": true, "slug": "a"]]
        let ports = try SerialPorts([
            port(["device": "/dev/b", "present": true, "consumers": used]),
            port(["device": "/dev/A", "present": true, "consumers": used]),
            port(["device": "/dev/c", "present": true, "consumers": []]),
            port(["device": "/dev/d", "present": false, "consumers": used]),
        ])
        #expect(ports.connected.map(\.device) == ["/dev/A", "/dev/b"])
        #expect(ports.available.map(\.device) == ["/dev/c"])
        #expect(ports.disconnected.map(\.device) == ["/dev/d"])
        #expect(ports.presentCount == 3)
        #expect(!ports.isEmpty)
        #expect(SerialPorts([]).isEmpty)
    }

    @Test func aPortNothingUsesSaysWhatCouldUseIt() throws {
        let matching: HADashboardValue = ["zha", "otbr"]
        #expect(try port(["matching_integrations": matching]).usableIntegrations == ["zha", "otbr"])
        #expect(try port([
            "matching_integrations": matching, "discovery_flows": [["flow_id": "f", "domain": "zha"]],
        ]).usableIntegrations == ["otbr"])
        #expect(try port([
            "matching_integrations": matching, "consumers": [["kind": "app", "slug": "a", "active": false]],
        ]).usableIntegrations.isEmpty)
    }

    @Test func modbusHoldsAPortByEitherPath() throws {
        let port = try port(["device": "/dev/serial/by-id/x", "resolved_device": "/dev/ttyUSB1"])
        #expect(port.isUsedByModbus(devices: ["/dev/ttyUSB1"]))
        #expect(port.isUsedByModbus(devices: ["/dev/serial/by-id/x"]))
        #expect(!port.isUsedByModbus(devices: ["/dev/ttyUSB2"]))
        #expect(try !self.port([:]).isUsedByModbus(devices: []))
    }

    @Test func aConsumerIsNamedByItsTitleThenItsIntegration() {
        let named = { (consumer: SerialPortConsumer) in consumer.name { "<\($0)>" } }
        #expect(named(SerialPortConsumer(kind: .configEntry, title: "Stick", domain: "zha")) == "Stick")
        #expect(named(SerialPortConsumer(kind: .configEntry, title: "", domain: "zha")) == "<zha>")
        #expect(named(SerialPortConsumer(kind: .app, slug: "core_zwave_js")) == "core_zwave_js")
        #expect(named(SerialPortConsumer(kind: .unknown)) == "")
    }

    @Test func anEntryLeadsToItsPanelWhileItRuns() {
        var entry = SerialPortConsumer(kind: .configEntry, domain: "zha", configEntryId: "01Z")
        #expect(entry.address(components: ["zha"]) == "/config/zha/dashboard?config_entry=01Z")
        #expect(entry.address(components: []) == "/config/integrations/integration/zha#config_entry=01Z")
        entry.isActive = false
        #expect(entry.address(components: ["zha"]) == "/config/integrations/integration/zha#config_entry=01Z")
        entry.domain = "rflink"
        entry.isActive = true
        #expect(entry.address(components: ["rflink"]) == "/config/integrations/integration/rflink#config_entry=01Z")
        entry.configEntryId = nil
        #expect(entry.address(components: ["rflink"]) == nil)
    }

    @Test func anAppLeadsToItsPageUnlessAnIntegrationStandsForIt() {
        var app = SerialPortConsumer(kind: .app, slug: "core_openthread_border_router")
        #expect(app.address(components: ["thread"]) == "/config/thread")
        #expect(app.address(components: []) == "/config/app/core_openthread_border_router/info")
        app.isActive = false
        #expect(app.address(components: ["thread"]) == "/config/app/core_openthread_border_router/info")
        app = SerialPortConsumer(kind: .app, slug: "core_zwave_js")
        #expect(app.address(components: ["zwave_js"]) == "/config/app/core_zwave_js/info")
        #expect(SerialPortConsumer(kind: .unknown, slug: "x").address(components: []) == nil)
    }
}
