import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the Zigbee panel sends the server, field by field, as `src/data/zha.ts` sends it.
struct ZHAServerRequestTests {
    private func command(_ request: ZHAServerRequest) -> HADashboardValue? {
        request.message.webSocketMessage
    }

    @Test func readingsAreSentWithTheirTypeAlone() {
        #expect(command(.devices) == ["type": "zha/devices"])
        #expect(command(.groupableDevices) == ["type": "zha/devices/groupable"])
        #expect(command(.groups) == ["type": "zha/groups"])
        #expect(command(.configuration) == ["type": "zha/configuration"])
        #expect(command(.networkSettings) == ["type": "zha/network/settings"])
        #expect(command(.networkBackups) == ["type": "zha/network/backups/list"])
        #expect(command(.createNetworkBackup) == ["type": "zha/network/backups/create"])
        #expect(command(.refreshTopology) == ["type": "zha/topology/update"])
    }

    @Test func aDeviceIsAskedForByItsAddress() {
        #expect(command(.device(ieee: "00:11:22")) == ["type": "zha/device", "ieee": "00:11:22"])
        #expect(command(.bindableDevices(ieee: "00:11:22")) == ["type": "zha/devices/bindable", "ieee": "00:11:22"])
        #expect(command(.clusters(ieee: "00:11:22")) == ["type": "zha/devices/clusters", "ieee": "00:11:22"])
    }

    @Test func devicesAreBoundBySourceAndTarget() {
        #expect(command(.bindDevices(sourceIEEE: "a", targetIEEE: "b"))
            == ["type": "zha/devices/bind", "source_ieee": "a", "target_ieee": "b"])
        #expect(command(.unbindDevices(sourceIEEE: "a", targetIEEE: "b"))
            == ["type": "zha/devices/unbind", "source_ieee": "a", "target_ieee": "b"])
    }

    @Test func aGroupBindingCarriesTheClustersAsTheServerSentThem() {
        let cluster = ZHACluster(name: "OnOff", clusterId: 6, endpointId: 1, type: "out")
        let bindings: HADashboardValue = [["name": "OnOff", "id": 6, "endpoint_id": 1, "type": "out"]]
        #expect(command(.bindDeviceToGroup(ieee: "a", groupId: 3, clusters: [cluster]))
            == ["type": "zha/groups/bind", "source_ieee": "a", "group_id": 3, "bindings": bindings])
        #expect(command(.unbindDeviceFromGroup(ieee: "a", groupId: 3, clusters: [cluster]))
            == ["type": "zha/groups/unbind", "source_ieee": "a", "group_id": 3, "bindings": bindings])
    }

    @Test func aClustersAttributesAndCommandsAreAskedForByItsPlace() {
        let fields: HADashboardValue = ["ieee": "a", "endpoint_id": 1, "cluster_id": 6, "cluster_type": "in"]
        #expect(command(.clusterAttributes(ieee: "a", endpointId: 1, clusterId: 6, clusterType: "in"))
            == fields.merging(["type": "zha/devices/clusters/attributes"]))
        #expect(command(.clusterCommands(ieee: "a", endpointId: 1, clusterId: 6, clusterType: "in"))
            == fields.merging(["type": "zha/devices/clusters/commands"]))
    }

    @Test func anAttributeIsReadWithTheManufacturerOnlyWhenOverridden() {
        var address = ZHAAttributeAddress(ieee: "a", endpointId: 1, clusterId: 6, clusterType: "in", attribute: 0)
        #expect(command(.readAttribute(address)) == [
            "type": "zha/devices/clusters/attributes/value", "ieee": "a", "endpoint_id": 1, "cluster_id": 6,
            "cluster_type": "in", "attribute": 0,
        ])
        address.manufacturer = 4476
        #expect(command(.readAttribute(address))?["manufacturer"] == 4476)
        #expect(ZHAAttributeAddress.manufacturerCode(from: "4476") == 4476)
        #expect(ZHAAttributeAddress.manufacturerCode(from: "12abc") == 12)
        #expect(ZHAAttributeAddress.manufacturerCode(from: "") == nil)
    }

    @Test func anAttributeIsWrittenThroughTheAction() {
        let address = ZHAAttributeAddress(ieee: "a", endpointId: 1, clusterId: 6, clusterType: "in", attribute: 16385)
        #expect(ZHAServerRequest.writeAttribute(address, value: "1").message == .action(
            domain: "zha",
            service: "set_zigbee_cluster_attribute",
            data: [
                "ieee": "a", "endpoint_id": 1, "cluster_id": 6, "cluster_type": "in", "attribute": 16385, "value": "1",
            ],
            target: nil,
            returnsResponse: false
        ))
    }

    @Test func aCommandIsIssuedThroughTheActionWithItsParametersWhenItHasAny() {
        let request = ZHAServerRequest.issueCommand(
            ieee: "a",
            endpointId: 1,
            clusterId: 6,
            clusterType: "in",
            command: 2,
            commandType: "server",
            parameters: ["on_time": 5]
        )
        #expect(request.message == .action(
            domain: "zha",
            service: "issue_zigbee_cluster_command",
            data: [
                "ieee": "a", "endpoint_id": 1, "cluster_id": 6, "cluster_type": "in", "command": 2,
                "command_type": "server", "params": ["on_time": 5],
            ],
            target: nil,
            returnsResponse: false
        ))
        let bare = ZHAServerRequest.issueCommand(
            ieee: "a",
            endpointId: 1,
            clusterId: 6,
            clusterType: "in",
            command: 2,
            commandType: "server",
            parameters: nil
        )
        #expect(bare.message.data["params"] == nil)
    }

    @Test func groupsAreMadeChangedAndRemoved() {
        let member = ZHAGroupMember(ieee: "a", endpointId: 1)
        // The endpoint goes as text, as the frontend takes it back out of the row's id.
        let members: HADashboardValue = [["ieee": "a", "endpoint_id": "1"]]
        #expect(command(.group(id: 3)) == ["type": "zha/group", "group_id": 3])
        #expect(command(.addGroup(name: "Lamps", id: nil, members: nil))
            == ["type": "zha/group/add", "group_name": "Lamps"])
        #expect(command(.addGroup(name: "Lamps", id: 12, members: [member]))
            == ["type": "zha/group/add", "group_name": "Lamps", "group_id": 12, "members": members])
        #expect(command(.removeGroups(ids: [3, 4])) == ["type": "zha/group/remove", "group_ids": [3, 4]])
        #expect(command(.addGroupMembers(groupId: 3, members: [member]))
            == ["type": "zha/group/members/add", "group_id": 3, "members": members])
        #expect(command(.removeGroupMembers(groupId: 3, members: [member]))
            == ["type": "zha/group/members/remove", "group_id": 3, "members": members])
    }

    @Test func theConfigurationIsSavedWhole() {
        let data: HADashboardValue = ["zha_options": ["enable_identify_on_join": false]]
        #expect(command(.updateConfiguration(data)) == ["type": "zha/configuration/update", "data": data])
    }

    @Test func theChannelIsChangedToANumberOrLeftToTheCoordinator() {
        #expect(command(.changeChannel(20)) == ["type": "zha/network/change_channel", "new_channel": 20])
        #expect(command(.changeChannel(nil)) == ["type": "zha/network/change_channel", "new_channel": "auto"])
    }

    @Test func aBackupIsRestoredWithTheForceFlag() {
        let backup: HADashboardValue = ["backup_time": "2026-12-22T10:00:00+00:00"]
        #expect(command(.restoreNetworkBackup(backup: backup, forceWriteEUI64: false))
            == ["type": "zha/network/backups/restore", "backup": backup, "ezsp_force_write_eui64": false])
    }

    @Test func aDeviceIsRemovedThroughTheAction() {
        #expect(ZHAServerRequest.removeDevice(ieee: "a").message == .action(
            domain: "zha",
            service: "remove",
            data: ["ieee": "a"],
            target: nil,
            returnsResponse: false
        ))
    }

    @Test func whatCannotBeTakenBackIsFlagged() {
        let destructive: [ZHAServerRequest] = [
            .removeDevice(ieee: "a"), .changeChannel(nil), .removeGroups(ids: [1]),
            .restoreNetworkBackup(backup: [:], forceWriteEUI64: false),
        ]
        for request in destructive {
            #expect(request.isDestructive)
            #expect(request.changesServer)
        }
        let readings: [ZHAServerRequest] = [
            .devices, .device(ieee: "a"), .bindableDevices(ieee: "a"), .groupableDevices, .clusters(ieee: "a"),
            .groups, .group(id: 1), .configuration, .networkSettings, .networkBackups, .createNetworkBackup,
            .readAttribute(ZHAAttributeAddress(ieee: "a", endpointId: 1, clusterId: 1, clusterType: "in", attribute: 0)),
        ]
        for request in readings {
            #expect(!request.changesServer)
            #expect(!request.isDestructive)
        }
        let changes: [ZHAServerRequest] = [
            .bindDevices(sourceIEEE: "a", targetIEEE: "b"), .addGroup(name: "x", id: nil, members: nil),
            .updateConfiguration([:]), .refreshTopology, .addGroupMembers(groupId: 1, members: []),
        ]
        for request in changes {
            #expect(request.changesServer)
            #expect(!request.isDestructive)
        }
    }

    @Test func theSubscriptionsOpenTheNetworkAndReconfigure() {
        #expect(ZHAServerSubscription.permitJoin(duration: ZHAServerSubscription.permitDuration, ieee: nil).message
            .webSocketMessage == ["type": "zha/devices/permit", "duration": 254])
        #expect(ZHAServerSubscription.permitJoin(duration: 254, ieee: "a").message.webSocketMessage
            == ["type": "zha/devices/permit", "duration": 254, "ieee": "a"])
        #expect(ZHAServerSubscription.reconfigure(ieee: "a").message.webSocketMessage
            == ["type": "zha/devices/reconfigure", "ieee": "a"])
        #expect(ZHAServerSubscription.permitJoin(duration: 254, ieee: nil).changesServer)
        #expect(!ZHAServerSubscription.reconfigure(ieee: "a").isDestructive)
    }

    @Test func theUmbrellaForwardsToTheProtocol() {
        let request = IntegrationsServerRequest.zha(.removeDevice(ieee: "a"))
        #expect(request.isDestructive)
        #expect(request.message == ZHAServerRequest.removeDevice(ieee: "a").message)
        #expect(IntegrationsServerSubscription.zha(.reconfigure(ieee: "a")).changesServer)
    }
}
