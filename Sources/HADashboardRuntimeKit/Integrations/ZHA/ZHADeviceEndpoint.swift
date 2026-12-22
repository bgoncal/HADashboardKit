import Foundation

/// An endpoint of a device with the entities on it (`ZHADeviceEndpoint`): what a group is made of.
public struct ZHADeviceEndpoint: Equatable, Sendable, Identifiable {
    public var device: ZHADevice
    public var endpointId: Int
    public var entities: [ZHAEntityReference]

    public init(device: ZHADevice, endpointId: Int, entities: [ZHAEntityReference] = []) {
        self.device = device
        self.endpointId = endpointId
        self.entities = entities
    }

    public init?(value: HADashboardValue) {
        guard let device = value["device"].flatMap(ZHADevice.init(value:)),
              let endpointId = value["endpoint_id"]?.intValue else {
            return nil
        }
        self.init(
            device: device,
            endpointId: endpointId,
            entities: (value["entities"]?.arrayValue ?? []).map(ZHAEntityReference.init(value:))
        )
    }

    public var id: String {
        "\(device.ieee)_\(endpointId)"
    }

    /// The endpoint as a member to add to a group or remove from it.
    public var member: ZHAGroupMember {
        ZHAGroupMember(ieee: device.ieee, endpointId: endpointId)
    }

    public static func list(from value: HADashboardValue) -> [ZHADeviceEndpoint] {
        (value.arrayValue ?? []).compactMap(ZHADeviceEndpoint.init(value:))
    }
}
