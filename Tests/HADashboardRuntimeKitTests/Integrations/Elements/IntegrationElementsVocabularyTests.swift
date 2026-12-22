import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The names the entry points of the integrations' panels go by: the frontend's.
struct IntegrationElementsVocabularyTests {
    @Test func theProtocolsAreTheFrontends() {
        #expect(IntegrationProtocol.allCases.map(\.rawValue) == ["zha", "zwave_js", "matter", "unknown"])
        #expect(IntegrationProtocol.offered == [.zha, .zwaveJS, .matter])
        #expect(IntegrationProtocol.offered.map(\.name) == ["Zigbee", "Z-Wave", "Matter"])
        #expect(IntegrationProtocol(domain: "zwave_js") == .zwaveJS)
        #expect(IntegrationProtocol(domain: "hue") == .unknown)
        #expect(IntegrationProtocol(domain: nil) == .unknown)
        #expect(IntegrationProtocol.unknown.name.isEmpty)
    }

    @Test func theDeviceDomainsAreInThePagesOrder() {
        #expect(IntegrationDeviceDomain.allCases.map(\.rawValue) == ["mqtt", "zha", "zwave_js", "matter", "unknown"])
        #expect(IntegrationDeviceDomain(domain: "esphome") == .unknown)
        #expect(IntegrationDeviceDomain(domain: nil) == .unknown)
        #expect(IntegrationDeviceDomain.elements(of: ["matter", "hue", "mqtt", "matter"]) == [.mqtt, .matter])
        #expect(IntegrationDeviceDomain.elements(of: ["esphome", "lorawan"]).isEmpty)
    }

    @Test func theDeviceActionsAreTheFrontends() {
        #expect(ZHADeviceAction.allCases.map(\.rawValue) == ["reconfigure", "add", "manage", "view_network", "remove"])
        #expect(ZWaveJSDeviceAction.allCases.map(\.rawValue) == [
            "add_node", "device_config", "reinterview_device", "refresh_values", "rebuild_routes", "node_statistics",
            "manage_credentials", "update_firmware", "hard_reset_controller", "remove", "unprovision",
        ])
        #expect(ZHADeviceAction.allCases.filter(\.isWarning) == [.remove])
        #expect(ZWaveJSDeviceAction.allCases.filter(\.isWarning) == [.remove, .unprovision])
    }

    @Test func aSignalStrengthIsAFigureOrTheReasonThereIsNone() {
        #expect(ZWaveJSSignalStrength(rssi: -67) == .dBm(-67))
        #expect(ZWaveJSSignalStrength(rssi: 127) == .error(.notAvailable))
        #expect(ZWaveJSSignalStrength(rssi: 126) == .error(.receiverSaturated))
        #expect(ZWaveJSSignalStrength(rssi: 125) == .error(.noSignalDetected))
    }
}
