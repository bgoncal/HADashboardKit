import Foundation

/// What a Zigbee device's page offers to do with it (`getZHADeviceActions`), in the frontend's
/// order.
public enum ZHADeviceAction: String, CaseIterable, Sendable {
    /// `dialog-zha-reconfigure-device`.
    case reconfigure
    /// Goes to `/config/zha/add/<ieee>`: adds devices through this one.
    case add
    /// Goes to `/config/zha/device/<ieee>/clusters`.
    case manage
    /// Goes to `/config/zha/visualization/<device registry id>`.
    case viewNetwork = "view_network"
    /// Removes the device from the network (the `zha.remove` action), after asking.
    case remove

    /// Whether the frontend draws the action as a warning, which the device page lists last.
    public var isWarning: Bool {
        self == .remove
    }

    /// The actions a device is offered.
    public static func actions(for device: ZHADevice) -> [ZHADeviceAction] {
        let isGreenPower = device.deviceType == .greenPower
        var actions: [ZHADeviceAction] = []
        if !device.isActiveCoordinator, !isGreenPower {
            actions.append(.reconfigure)
        }
        if device.powerSource == "Mains", device.deviceType == .router || device.deviceType == .coordinator {
            actions.append(.add)
        }
        if !isGreenPower {
            actions += [.manage, .viewNetwork]
        }
        if !device.isActiveCoordinator {
            actions.append(.remove)
        }
        return actions
    }

    /// The address the action goes to, for the ones that go somewhere.
    public func address(for device: ZHADevice) -> String? {
        switch self {
        case .add: "/config/zha/add/\(device.ieee)"
        case .manage: "/config/zha/device/\(device.ieee)/clusters"
        case .viewNetwork: "/config/zha/visualization/\(device.deviceRegistryId ?? "")"
        case .reconfigure, .remove: nil
        }
    }

    /// The device's Zigbee address among a registry device's connections
    /// (`connections.find((conn) => conn[0] === "zigbee")`).
    public static func ieee(in connections: [[String]]) -> String? {
        connections.first { $0.count == 2 && $0[0] == "zigbee" }?[1]
    }
}
