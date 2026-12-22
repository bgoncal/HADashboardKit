import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The Modbus panel (`src/data/modbus.ts`).
struct ModbusTests {
    @Test func theRequestsAreSentAsTheFrontendSendsThem() {
        #expect(ModbusServerRequest.connections.message.webSocketMessage == ["type": "modbus/connections/list"])
        #expect(ModbusServerRequest.configEntries.message.webSocketMessage == ["type": "config_entries/get"])
        #expect(!ModbusServerRequest.connections.changesServer)
        #expect(!IntegrationsServerRequest.modbus(.connections).isDestructive)
    }

    @Test func theAddressIsRead() {
        #expect(ModbusRoute(address: "/config/modbus") == .dashboard)
        #expect(IntegrationsRoute(address: "/config/modbus?config_entry=01X") == .modbus(.dashboard))
        #expect(ModbusRoute.dashboard.address == "/config/modbus")
        #expect(ModbusRoute(address: "/config/modbus/more") == nil)
    }

    @Test func theVocabulariesAreTheFrontends() {
        #expect(ModbusTransport.allCases.map(\.rawValue) == ["tcp", "udp", "serial", "unknown"])
        #expect(ModbusTransport(name: "rtuovertcp") == .unknown)
        #expect(ModbusConnectionSource.allCases.map(\.rawValue) == ["config_entry", "yaml", "unknown"])
    }

    @Test func connectionsAreReadAndSortedByAddress() {
        let connections = ModbusConnection.list(from: ["connections": [
            [
                "endpoint": ["serial", "/dev/ttyUSB1"], "connected": true, "source": "yaml",
                "units": ["heat_pump": [1]],
            ],
            [
                "endpoint": ["tcp", "192.0.2.40", 502], "connected": false, "source": "config_entry",
                "units": ["01B": [3], "01A": [1, 2]],
            ],
        ]])
        #expect(connections.map(\.endpointTarget) == ["/dev/ttyUSB1", "192.0.2.40:502"])
        #expect(connections[0].serialDevice == "/dev/ttyUSB1")
        #expect(connections[0].transport == .serial)
        #expect(connections[0].source == .yaml)
        #expect(connections[0].unitCount == 1)
        #expect(connections[1].serialDevice == nil)
        #expect(connections[1].port == 502)
        #expect(!connections[1].isConnected)
        #expect(connections[1].holders == [
            ModbusConnection.Holder(id: "01A", units: [1, 2]), ModbusConnection.Holder(id: "01B", units: [3]),
        ])
        #expect(connections[1].unitCount == 3)
        #expect(ModbusConnection(value: ["endpoint": ["tcp"]]) == nil)
    }
}
