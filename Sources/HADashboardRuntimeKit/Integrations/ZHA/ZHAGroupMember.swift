import Foundation

/// An endpoint of a device as a member of a group (`ZHAGroupMember`).
public struct ZHAGroupMember: Hashable, Sendable {
    public var ieee: String
    public var endpointId: Int

    public init(ieee: String, endpointId: Int) {
        self.ieee = ieee
        self.endpointId = endpointId
    }

    /// As the frontend sends it: the endpoint as text, since the pages take it back out of the
    /// row's id (`"<ieee>_<endpoint>".split("_")`).
    public var value: HADashboardValue {
        ["ieee": .string(ieee), "endpoint_id": .string(String(endpointId))]
    }
}
