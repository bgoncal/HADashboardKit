import Foundation

/// A Zigbee group (`ZHAGroup`): its name, its id, and the endpoints in it.
public struct ZHAGroup: Equatable, Sendable, Identifiable {
    public var name: String
    public var groupId: Int
    public var members: [ZHADeviceEndpoint]

    public init(name: String, groupId: Int, members: [ZHADeviceEndpoint] = []) {
        self.name = name
        self.groupId = groupId
        self.members = members
    }

    public init?(value: HADashboardValue) {
        guard let groupId = value["group_id"]?.intValue else {
            return nil
        }
        self.init(
            name: value["name"]?.stringValue ?? "",
            groupId: groupId,
            members: ZHADeviceEndpoint.list(from: value["members"] ?? [])
        )
    }

    public var id: Int { groupId }

    /// The id as the frontend writes it (`formatAsPaddedHex`).
    public var formattedId: String {
        ZHADevice.paddedHex(groupId)
    }

    /// The groups of a `zha/groups` answer, by name as the frontend's table sorts them.
    public static func list(from value: HADashboardValue) -> [ZHAGroup] {
        (value.arrayValue ?? []).compactMap(ZHAGroup.init(value:))
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
