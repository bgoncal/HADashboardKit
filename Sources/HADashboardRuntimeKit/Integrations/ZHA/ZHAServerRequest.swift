import Foundation

/// What the Zigbee panel reads from the server or asks it to do, one case per call, with the
/// fields the frontend sends (`src/data/zha.ts`, and the services its pages call).
public enum ZHAServerRequest: IntegrationPanelRequest {
    /// `zha/devices`: every device of the network, the coordinator among them.
    case devices
    /// `zha/device`: one device, by its IEEE address.
    case device(ieee: String)
    /// `zha/devices/bindable`: the devices one device can be bound to.
    case bindableDevices(ieee: String)
    /// `zha/devices/groupable`: the endpoints that can be members of a group.
    case groupableDevices
    /// `zha/devices/bind`.
    case bindDevices(sourceIEEE: String, targetIEEE: String)
    /// `zha/devices/unbind`.
    case unbindDevices(sourceIEEE: String, targetIEEE: String)
    /// `zha/groups/bind`: binds clusters of a device to a group.
    case bindDeviceToGroup(ieee: String, groupId: Int, clusters: [ZHACluster])
    /// `zha/groups/unbind`.
    case unbindDeviceFromGroup(ieee: String, groupId: Int, clusters: [ZHACluster])
    /// `zha/devices/clusters`: the clusters of a device.
    case clusters(ieee: String)
    /// `zha/devices/clusters/attributes`: the attributes of a cluster.
    case clusterAttributes(ieee: String, endpointId: Int, clusterId: Int, clusterType: String)
    /// `zha/devices/clusters/commands`: the commands of a cluster.
    case clusterCommands(ieee: String, endpointId: Int, clusterId: Int, clusterType: String)
    /// `zha/devices/clusters/attributes/value`: reads an attribute from the device.
    case readAttribute(ZHAAttributeAddress)
    /// The `zha.set_zigbee_cluster_attribute` action: writes an attribute to the device.
    case writeAttribute(ZHAAttributeAddress, value: String)
    /// The `zha.issue_zigbee_cluster_command` action.
    case issueCommand(
        ieee: String,
        endpointId: Int,
        clusterId: Int,
        clusterType: String,
        command: Int,
        commandType: String,
        parameters: HADashboardValue?
    )
    /// `zha/groups`.
    case groups
    /// `zha/group`: one group, by its id.
    case group(id: Int)
    /// `zha/group/add`: a new group, with an id of the caller's choice or the server's, and its
    /// first members.
    case addGroup(name: String, id: Int?, members: [ZHAGroupMember]?)
    /// `zha/group/remove`: deletes groups.
    case removeGroups(ids: [Int])
    /// `zha/group/members/add`.
    case addGroupMembers(groupId: Int, members: [ZHAGroupMember])
    /// `zha/group/members/remove`.
    case removeGroupMembers(groupId: Int, members: [ZHAGroupMember])
    /// `zha/configuration`: the options and their forms.
    case configuration
    /// `zha/configuration/update`: saves the options, every section at once.
    case updateConfiguration(HADashboardValue)
    /// `zha/network/settings`: the network's channel, ids and adapter.
    case networkSettings
    /// `zha/network/backups/create`: reads a backup of the network from the coordinator.
    case createNetworkBackup
    /// `zha/network/backups/list`.
    case networkBackups
    /// `zha/network/backups/restore`: writes a backup to the coordinator, replacing its network.
    case restoreNetworkBackup(backup: HADashboardValue, forceWriteEUI64: Bool)
    /// `zha/network/change_channel`: moves the network to another channel, `nil` for the one the
    /// coordinator finds best (`"auto"`).
    case changeChannel(Int?)
    /// `zha/topology/update`: scans the neighbours of every device again.
    case refreshTopology
    /// The `zha.remove` action: removes a device from the network.
    case removeDevice(ieee: String)

    public var message: IntegrationServerMessage {
        switch self {
        case .devices:
            .command(type: "zha/devices", data: [:])
        case let .device(ieee):
            .command(type: "zha/device", data: ["ieee": .string(ieee)])
        case let .bindableDevices(ieee):
            .command(type: "zha/devices/bindable", data: ["ieee": .string(ieee)])
        case .groupableDevices:
            .command(type: "zha/devices/groupable", data: [:])
        case let .bindDevices(source, target):
            .command(type: "zha/devices/bind", data: ["source_ieee": .string(source), "target_ieee": .string(target)])
        case let .unbindDevices(source, target):
            .command(
                type: "zha/devices/unbind",
                data: ["source_ieee": .string(source), "target_ieee": .string(target)]
            )
        case let .bindDeviceToGroup(ieee, groupId, clusters):
            .command(type: "zha/groups/bind", data: Self.groupBinding(ieee, groupId, clusters))
        case let .unbindDeviceFromGroup(ieee, groupId, clusters):
            .command(type: "zha/groups/unbind", data: Self.groupBinding(ieee, groupId, clusters))
        case let .clusters(ieee):
            .command(type: "zha/devices/clusters", data: ["ieee": .string(ieee)])
        case let .clusterAttributes(ieee, endpointId, clusterId, clusterType):
            .command(
                type: "zha/devices/clusters/attributes",
                data: Self.cluster(ieee, endpointId, clusterId, clusterType)
            )
        case let .clusterCommands(ieee, endpointId, clusterId, clusterType):
            .command(
                type: "zha/devices/clusters/commands",
                data: Self.cluster(ieee, endpointId, clusterId, clusterType)
            )
        case let .readAttribute(address):
            .command(type: "zha/devices/clusters/attributes/value", data: .object(address.fields))
        case let .writeAttribute(address, value):
            .action(
                domain: "zha",
                service: "set_zigbee_cluster_attribute",
                data: .object(address.fields.merging(["value": .string(value)]) { _, new in new }),
                target: nil,
                returnsResponse: false
            )
        case let .issueCommand(ieee, endpointId, clusterId, clusterType, command, commandType, parameters):
            .action(
                domain: "zha",
                service: "issue_zigbee_cluster_command",
                data: Self.cluster(ieee, endpointId, clusterId, clusterType).merging([
                    "command": .number(Double(command)),
                    "command_type": .string(commandType),
                    "params": parameters ?? .null,
                ]),
                target: nil,
                returnsResponse: false
            )
        case .groups:
            .command(type: "zha/groups", data: [:])
        case let .group(id):
            .command(type: "zha/group", data: ["group_id": .number(Double(id))])
        case let .addGroup(name, id, members):
            .command(type: "zha/group/add", data: Self.newGroup(name, id, members))
        case let .removeGroups(ids):
            .command(type: "zha/group/remove", data: ["group_ids": .array(ids.map { .number(Double($0)) })])
        case let .addGroupMembers(groupId, members):
            .command(type: "zha/group/members/add", data: Self.members(groupId, members))
        case let .removeGroupMembers(groupId, members):
            .command(type: "zha/group/members/remove", data: Self.members(groupId, members))
        case .configuration:
            .command(type: "zha/configuration", data: [:])
        case let .updateConfiguration(data):
            .command(type: "zha/configuration/update", data: ["data": data])
        case .networkSettings:
            .command(type: "zha/network/settings", data: [:])
        case .createNetworkBackup:
            .command(type: "zha/network/backups/create", data: [:])
        case .networkBackups:
            .command(type: "zha/network/backups/list", data: [:])
        case let .restoreNetworkBackup(backup, forceWriteEUI64):
            .command(
                type: "zha/network/backups/restore",
                data: ["backup": backup, "ezsp_force_write_eui64": .bool(forceWriteEUI64)]
            )
        case let .changeChannel(channel):
            .command(
                type: "zha/network/change_channel",
                data: ["new_channel": channel.map { .number(Double($0)) } ?? "auto"]
            )
        case .refreshTopology:
            .command(type: "zha/topology/update", data: [:])
        case let .removeDevice(ieee):
            .action(domain: "zha", service: "remove", data: ["ieee": .string(ieee)], target: nil, returnsResponse: false)
        }
    }

    public var changesServer: Bool {
        switch self {
        case .devices, .device, .bindableDevices, .groupableDevices, .clusters, .clusterAttributes, .clusterCommands,
             .groups, .group, .configuration, .networkSettings, .networkBackups:
            false
        // Reading an attribute asks the device itself, and a backup is read from the coordinator:
        // neither changes anything.
        case .readAttribute, .createNetworkBackup:
            false
        case .bindDevices, .unbindDevices, .bindDeviceToGroup, .unbindDeviceFromGroup, .writeAttribute, .issueCommand,
             .addGroup, .removeGroups, .addGroupMembers, .removeGroupMembers, .updateConfiguration,
             .restoreNetworkBackup, .changeChannel, .refreshTopology, .removeDevice:
            true
        }
    }

    public var isDestructive: Bool {
        switch self {
        case .removeGroups, .restoreNetworkBackup, .changeChannel, .removeDevice:
            true
        default:
            false
        }
    }

    private static func cluster(
        _ ieee: String,
        _ endpointId: Int,
        _ clusterId: Int,
        _ clusterType: String
    ) -> HADashboardValue {
        [
            "ieee": .string(ieee),
            "endpoint_id": .number(Double(endpointId)),
            "cluster_id": .number(Double(clusterId)),
            "cluster_type": .string(clusterType),
        ]
    }

    private static func groupBinding(_ ieee: String, _ groupId: Int, _ clusters: [ZHACluster]) -> HADashboardValue {
        [
            "source_ieee": .string(ieee),
            "group_id": .number(Double(groupId)),
            "bindings": .array(clusters.map(\.value)),
        ]
    }

    private static func members(_ groupId: Int, _ members: [ZHAGroupMember]) -> HADashboardValue {
        ["group_id": .number(Double(groupId)), "members": .array(members.map(\.value))]
    }

    /// `group_id` and `members` are left out when the frontend leaves them undefined.
    private static func newGroup(_ name: String, _ id: Int?, _ members: [ZHAGroupMember]?) -> HADashboardValue {
        var data: [String: HADashboardValue] = ["group_name": .string(name)]
        if let id {
            data["group_id"] = .number(Double(id))
        }
        if let members {
            data["members"] = .array(members.map(\.value))
        }
        return .object(data)
    }
}
