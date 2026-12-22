import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the Z-Wave panel reads of the server's answers.
struct ZWaveJSModelsTests {
    static let network: HADashboardValue = [
        "client": [
            "state": "connected", "ws_server_url": "ws://core-zwave-js:3000", "server_version": "3.4.0",
            "driver_version": "15.20.1",
        ],
        "controller": [
            "home_id": 3_735_928_559, "sdk_version": "7.23.1", "own_node_id": 1, "rf_region": 0,
            "firmware_version": "7.23", "is_rebuilding_routes": false, "inclusion_state": 0,
            "supports_long_range": true,
            "nodes": [
                ["node_id": 1, "ready": true, "status": 4, "is_controller_node": true, "has_firmware_update_cc": false],
                [
                    "node_id": 5, "ready": true, "status": 1, "is_secure": true, "is_routing": true,
                    "zwave_plus_version": 2, "highest_security_class": 1, "is_controller_node": false,
                    "has_firmware_update_cc": true,
                ],
                ["node_id": 7, "ready": false, "status": 3, "is_controller_node": false, "has_firmware_update_cc": false],
                ["node_id": 9, "ready": false, "status": 2, "is_controller_node": false, "has_firmware_update_cc": false],
            ],
        ],
    ]

    @Test func aNetworkIsRead() {
        let network = ZWaveJSNetwork(value: Self.network)
        #expect(network.isConnected)
        #expect(network.allowsInclusion)
        #expect(network.client.driverVersion == "15.20.1")
        #expect(network.client.serverURL == "ws://core-zwave-js:3000")
        #expect(network.controller.homeId == 3_735_928_559)
        #expect(network.controller.rfRegion == .europe)
        #expect(network.controller.supportsLongRange)
        #expect(network.controller.nodes.map(\.nodeId) == [1, 5, 7, 9])
        #expect(network.controller.nodes[1].highestSecurityClass == .s2Authenticated)
        #expect(network.controller.nodes[1].status == .asleep)
        #expect(network.offlineCount == 1)
        // Not ready, the dead one aside.
        #expect(network.notReadyCount == 1)
    }

    @Test func aBusyOrDisconnectedNetworkAllowsNoInclusion() {
        var network = ZWaveJSNetwork(value: Self.network)
        network.controller.inclusionState = .including
        #expect(!network.allowsInclusion)
        network.controller.inclusionState = .smartStart
        #expect(network.allowsInclusion)
        network.client.state = .disconnected
        #expect(!network.allowsInclusion)
        #expect(!ZWaveJSNetwork(value: [:]).isConnected)
    }

    @Test func provisioningEntriesAreReadAndCounted() {
        let entries = ZWaveJSProvisioningEntry.list(from: [
            ["dsk": "11111-22222", "securityClasses": [0, 1, 2], "status": 0, "device_id": "dev1"],
            ["dsk": "33333-44444", "securityClasses": [7], "status": 0, "nodeId": 12],
            ["dsk": "55555-66666", "securityClasses": [], "status": 1],
            ["securityClasses": []],
        ])
        #expect(entries.map(\.dsk) == ["11111-22222", "33333-44444", "55555-66666"])
        #expect(entries[0].securityClasses == [.s2Unauthenticated, .s2Authenticated, .s2AccessControl])
        #expect(entries[0].deviceId == "dev1")
        #expect(entries[1].nodeId == 12)
        #expect(entries[2].status == .inactive)
        // Not included, and active.
        #expect(ZWaveJSProvisioningEntry.waitingCount(in: entries) == 1)
    }

    @Test func dataCollectionIsOnWhenOptedInOrEnabled() {
        #expect(ZWaveJSDataCollectionStatus(value: ["enabled": false, "opted_in": true]).isOn)
        #expect(ZWaveJSDataCollectionStatus(value: ["enabled": true, "opted_in": false]).isOn)
        #expect(!ZWaveJSDataCollectionStatus(value: ["enabled": false, "opted_in": false]).isOn)
        #expect(!ZWaveJSDataCollectionStatus(value: ["enabled": .null, "opted_in": .null]).isOn)
    }

    @Test func aLogUpdateIsLinesOrAConfig() {
        #expect(ZWaveJSLogUpdate(value: [
            "type": "log_message",
            "log_message": ["timestamp": "t", "level": "info", "primary_tags": "", "message": ["a", "b"]],
        ]) == .lines(["a", "b"]))
        #expect(ZWaveJSLogUpdate(value: ["type": "log_message", "log_message": ["message": "one"]]) == .lines(["one"]))
        #expect(ZWaveJSLogUpdate(value: [
            "type": "log_config",
            "log_config": ["level": "debug", "enabled": true, "filename": "", "log_to_file": false, "force_console": false],
        ]) == .config(ZWaveJSLogConfig(level: "debug", isEnabled: true, filename: "", logsToFile: false, forcesConsole: false)))
        #expect(ZWaveJSLogUpdate(value: ["type": "other"]) == nil)
    }

    @Test func statisticsAreRead() {
        let controller = ZWaveJSControllerStatistics(value: [
            "event": "statistics updated", "source": "controller", "messages_tx": 120, "messages_rx": 118,
            "messages_dropped_tx": 0, "messages_dropped_rx": 1, "nak": 0, "can": 2, "timeout_ack": 0,
            "timeout_response": 3, "timeout_callback": 0,
        ])
        #expect(ZWaveJSControllerStatistics.Figure.allCases.map(\.rawValue) == [
            "messages_tx", "messages_rx", "messages_dropped_tx", "messages_dropped_rx", "nak", "can", "timeout_ack",
            "timeout_response", "timeout_callback",
        ])
        #expect(controller[.messagesTX] == 120)
        #expect(controller[.can] == 2)
        let node = ZWaveJSNodeStatistics(value: [
            "commands_tx": 10, "commands_rx": 9, "commands_dropped_tx": 1, "commands_dropped_rx": 0,
            "timeout_response": 2, "rtt": 31.5, "rssi": -72,
            "lwr": [
                "protocol_data_rate": 3, "repeaters": ["dev2"], "rssi": 127, "repeater_rssi": [-80],
                "route_failed_between": ["dev2", "dev3"],
            ],
            "nlwr": .null,
        ])
        #expect(node.commandsTX == 10)
        #expect(node.rtt == 31.5)
        #expect(node.rssi == -72)
        #expect(node.lwr == ZWaveJSRouteStatistics(
            protocolDataRate: .zwave100k,
            repeaters: ["dev2"],
            rssi: 127,
            repeaterRSSI: [-80],
            routeFailedBetween: ["dev2", "dev3"]
        ))
        #expect(node.nlwr == nil)
    }

    @Test func capabilitiesAndAlertsAreRead() {
        let capabilities = ZWaveJSEndpointCapability.byEndpoint(from: [
            "0": [["id": 112, "name": "Configuration", "version": 4, "is_secure": true]],
            "1": [["id": 37, "name": "Binary Switch", "version": 2, "is_secure": false]],
        ])
        #expect(capabilities[0]?.first?.name == "Configuration")
        #expect(capabilities[1]?.first?.id == 37)
        #expect(ZWaveJSConfigParameter.canResetAll(capabilities: capabilities))
        #expect(!ZWaveJSConfigParameter.canResetAll(capabilities: [0: [ZWaveJSEndpointCapability(
            id: 112,
            name: "Configuration",
            version: 3
        )]]))
        let alerts = ZWaveJSNodeAlerts(value: [
            "comments": [["level": "warning", "text": "Needs firmware 1.2"], ["level": "odd", "text": "x"]],
            "is_embedded": false,
        ])
        #expect(alerts.comments.map(\.level) == [.warning, .unknown])
        #expect(alerts.isEmbedded == false)
        let firmware = ZWaveJSFirmwareUpdateCapabilities(value: [
            "firmware_upgradable": true, "firmware_targets": [0, 1], "continues_to_function": true,
            "supports_activation": false,
        ])
        #expect(firmware.isUpgradable)
        #expect(firmware.firmwareTargets == [0, 1])
        #expect(!ZWaveJSFirmwareUpdateCapabilities(value: ["firmware_upgradable": false]).isUpgradable)
    }
}
