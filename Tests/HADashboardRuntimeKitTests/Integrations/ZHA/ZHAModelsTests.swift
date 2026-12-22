import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the Zigbee pages read from the server's answers.
struct ZHAModelsTests {
    static let bulb: HADashboardValue = [
        "ieee": "00:0d:6f:00:0a:90:69:e7", "nwk": 6699, "name": "IKEA TRADFRI bulb", "user_given_name": "Desk lamp",
        "available": true, "lqi": 180, "rssi": -52, "last_seen": "2026-12-22T09:58:00", "manufacturer": "IKEA",
        "model": "TRADFRI bulb E27", "quirk_applied": true, "quirk_class": "zhaquirks.ikea.Bulb",
        "entities": [["entity_id": "light.desk_lamp", "name": "", "original_name": "Light"]],
        "manufacturer_code": 4476, "device_reg_id": "dev1", "power_source": "Mains", "area_id": "office",
        "device_type": "Router", "active_coordinator": false, "signature": ["node_descriptor": ["logical_type": 1]],
        "neighbors": [["ieee": "00:11", "nwk": "0x1234", "lqi": "200", "depth": "1", "relationship": "Child"]],
        "routes": [],
    ]

    @Test func theVocabulariesAreTheFrontends() {
        #expect(ZHADeviceType.allCases.map(\.rawValue) == ["Coordinator", "Router", "EndDevice", "GreenPower", "unknown"])
        #expect(ZHADeviceType(name: "Repeater") == .unknown)
        #expect(ZHADeviceType(name: nil) == .unknown)
        #expect(ZHAPairingStatus.allCases.map(\.rawValue)
            == ["PAIRED", "INTERVIEW_COMPLETE", "CONFIGURED", "INITIALIZED", "unknown"])
        #expect(ZHAPairingStatus.allCases.filter(\.isIncomplete) == [.paired, .interviewComplete, .configured])
        #expect(ZHAOption.allCases.map(\.rawValue) == [
            "enable_identify_on_join", "default_light_transition", "enhanced_light_transition",
            "light_transitioning_flag", "group_members_assume_state", "consider_unavailable_mains",
            "consider_unavailable_battery", "enable_mains_startup_polling",
        ])
        #expect(ZHASignalBand.allCases.map(\.rawValue) == ["strong", "fair", "weak", "offline", "unknown"])
        #expect(ZHAHealthFinding.allCases.map(\.rawValue)
            == ["offline", "setup_unfinished", "weak_signal", "low_battery"])
        #expect(ZHAPermitEvent.deviceMessageTypes
            == ["device_joined", "raw_device_initialized", "device_fully_initialized"])
    }

    @Test func aDeviceIsRead() throws {
        let device = try #require(ZHADevice(value: Self.bulb))
        #expect(device.ieee == "00:0d:6f:00:0a:90:69:e7")
        #expect(device.displayName == "Desk lamp")
        #expect(device.formattedNWK == "0x1a2b")
        #expect(device.pageTabs == [.clusters, .bindings, .signature, .neighbors])
        #expect(device.canAddDevicesVia)
        #expect(device.greenPowerSourceId == nil)
        #expect(device.deviceType == .router)
        #expect(device.lqi == 180)
        #expect(device.quirkApplied)
        #expect(device.deviceRegistryId == "dev1")
        #expect(device.neighbors.first?.linkQuality == 200)
        #expect(device.neighbors.first?.isChild == true)
        #expect(device.entities.first?.displayName(deviceName: "Desk lamp") == "Desk lamp")
        #expect(ZHAEntityReference(name: nil, originalName: "Light").displayName(deviceName: "x") == "Light")
        #expect(ZHADevice(value: ["name": "No address"]) == nil)
        let switchDevice = ZHADevice(
            ieee: "gp", name: "Switch", deviceType: .greenPower, signature: ["src_id": 23_456_789]
        )
        #expect(switchDevice.pageTabs == [.signature])
        #expect(switchDevice.greenPowerSourceId == "0x0165EC15")
        #expect(ZHADeviceTab.allCases.map(\.rawValue) == ["clusters", "bindings", "signature", "neighbors"])
    }

    @Test func aGroupIsReadWithItsMembers() throws {
        let group = try #require(ZHAGroup(value: [
            "name": "Lamps", "group_id": 3,
            "members": [["device": Self.bulb, "endpoint_id": 1, "entities": [["entity_id": "light.desk_lamp"]]]],
        ]))
        #expect(group.formattedId == "0x0003")
        #expect(group.members.first?.member == ZHAGroupMember(ieee: "00:0d:6f:00:0a:90:69:e7", endpointId: 1))
        #expect(group.members.first?.id == "00:0d:6f:00:0a:90:69:e7_1")
        #expect(ZHAGroup.list(from: [["name": "b", "group_id": 2], ["name": "A", "group_id": 1]]).map(\.name)
            == ["A", "b"])
    }

    @Test func clustersAndTheirItemsAreSortedByName() {
        let clusters = ZHACluster.list(from: [
            ["name": "OnOff", "id": 6, "endpoint_id": 1, "type": "in"],
            ["name": "Basic", "id": 0, "endpoint_id": 1, "type": "in"],
        ])
        #expect(clusters.map(\.name) == ["Basic", "OnOff"])
        #expect(clusters.first?.id == "1-0-in")
        #expect(ZHACluster.hex(6) == "0x0006")
        let items = ZHAClusterItem.list(from: [
            ["name": "on", "id": 1, "type": "server", "schema": []],
            ["name": "off", "id": 0, "type": "server", "schema": [["name": "x", "required": true]]],
        ])
        #expect(items.map(\.name) == ["off", "on"])
        #expect(items.first?.label == "off (id: 0x0000)")
        #expect(items.first?.schema.count == 1)
    }

    @Test func theNetworkSettingsAreRead() {
        let settings = ZHANetworkSettings(value: [
            "settings": [
                "network_info": ["channel": 15, "pan_id": "1A2B", "extended_pan_id": "aa:bb:cc:dd:ee:ff:00:11"],
                "node_info": ["ieee": "00:12:4b:00:01:02:03:04"],
            ],
            "radio_type": "ezsp",
            "device": ["path": "/dev/ttyUSB0", "baudrate": 115_200],
        ])
        #expect(settings.channel == 15)
        #expect(settings.panId == "1A2B")
        #expect(settings.coordinatorIEEE == "00:12:4b:00:01:02:03:04")
        #expect(settings.showsBaudrate)
        #expect(!settings.isMultiprotocol)
        let shared = ZHANetworkSettings(devicePath: "socket://core-silabs-multiprotocol:9999", baudrate: 115_200)
        #expect(shared.isMultiprotocol)
        #expect(!shared.showsBaudrate)
        #expect(ZHANetworkSettings.channels == Array(11 ... 26))
    }

    @Test func aBackupIsNamedAsTheFrontendNamesItsFile() {
        let complete = ZHANetworkBackupResult(value: [
            "backup": ["backup_time": "2026-12-22T10:00:00+00:00", "network_info": ["channel": 15]],
            "is_complete": true,
        ])
        #expect(complete.fileBaseName == "ZHA backup 2026-12-22T10-00-00.000Z")
        #expect(complete.fileText?.contains("\"channel\" : 15") == true)
        let partial = ZHANetworkBackupResult(value: ["backup": ["backup_time": "2026-12-22T10:00:00+00:00"]])
        #expect(partial.fileBaseName == "Incomplete ZHA backup 2026-12-22T10-00-00.000Z")
    }

    @Test func theOptionsFallBackOnTheFrontendsDefaults() {
        var configuration = ZHAConfiguration(value: [
            "data": ["zha_options": ["consider_unavailable_mains": 5400, "enable_identify_on_join": false]],
            "schemas": ["zha_options": [], "zha_alarm_options": [["name": "alarm_master_code"]]],
        ])
        #expect(!configuration.bool(.enableIdentifyOnJoin))
        #expect(configuration.bool(.lightTransitioningFlag))
        #expect(!configuration.bool(.enhancedLightTransition))
        #expect(configuration.number(.defaultLightTransition) == 0)
        #expect(configuration.number(.considerUnavailableBattery) == 21600)
        #expect(configuration.isCustomTimeout(.considerUnavailableMains))
        #expect(!configuration.isCustomTimeout(.considerUnavailableBattery))
        #expect(configuration.otherSections == ["zha_alarm_options"])
        configuration.set(.considerUnavailableMains, to: 7200)
        #expect(!configuration.isCustomTimeout(.considerUnavailableMains))
        #expect(configuration.dataValue == [
            "zha_options": ["consider_unavailable_mains": 7200, "enable_identify_on_join": false],
        ])
    }

    @Test func aPermitMessageIsALogLineOrADevice() {
        #expect(ZHAPermitEvent(value: ["type": "log_output", "log_entry": ["message": "Joined"]]) == .log("Joined"))
        var joined = Self.bulb.objectValue ?? [:]
        joined["pairing_status"] = "INTERVIEW_COMPLETE"
        guard case let .device(device) = ZHAPermitEvent(value: [
            "type": "raw_device_initialized", "device_info": .object(joined),
        ]) else {
            Issue.record("not a device")
            return
        }
        #expect(device.pairingStatus == .interviewComplete)
        #expect(ZHAPermitEvent(value: ["type": "made_up"]) == .unknown)
    }

    @Test func aReconfigurationFollowsItsMessages() {
        var run = ZHAReconfiguration()
        #expect(run.status == nil)
        run.start(clusters: [
            ZHACluster(name: "OnOff", clusterId: 6, endpointId: 1, type: "in"),
            ZHACluster(name: "LevelControl", clusterId: 8, endpointId: 1, type: "in"),
        ])
        #expect(run.status == .started)
        let boundIsDone = run.handle([
            "type": "zha_channel_bind",
            "zha_channel_msg_data": ["cluster_name": "OnOff", "cluster_id": 6, "success": true],
        ])
        #expect(!boundIsDone)
        #expect(run.stages == [.binding])
        #expect(run.clusters[0].bindSuccess == true)
        let reportedIsDone = run.handle([
            "type": "zha_channel_configure_reporting",
            "zha_channel_msg_data": ["cluster_name": "OnOff", "cluster_id": 6, "attributes": [
                ["id": 0, "name": "on_off", "status": "SUCCESS", "min": 0, "max": 900, "change": 1],
            ]],
        ])
        #expect(!reportedIsDone)
        #expect(run.stages == [.binding, .reporting])
        #expect(run.clusters[0].attributes.first?.isSuccess == true)
        let isDone = run.handle(["type": "zha_channel_cfg_done"])
        #expect(isDone)
        #expect(run.status == .finished)
    }

    @Test func aBindingThatFailedMakesTheReconfigurationFail() {
        var run = ZHAReconfiguration()
        run.start(clusters: [ZHACluster(name: "OnOff", clusterId: 6, endpointId: 1, type: "in")])
        run.handle(["type": "zha_channel_bind", "zha_channel_msg_data": ["cluster_id": 6, "success": false]])
        run.handle(["type": "zha_channel_cfg_done"])
        #expect(run.status == .failed)
        #expect(run.clusters[0].bindSuccess == false)
    }
}
