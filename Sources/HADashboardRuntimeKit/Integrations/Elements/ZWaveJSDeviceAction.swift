import Foundation

/// What a Z-Wave device's page offers to do with it (`getZwaveDeviceActions`).
public enum ZWaveJSDeviceAction: String, CaseIterable, Sendable {
    /// The controller's: `dialog-zwave_js-add-node`.
    case addNode = "add_node"
    /// Goes to `/config/zwave_js/node_config/<device>?config_entry=<entry>`.
    case deviceConfig = "device_config"
    case reinterview = "reinterview_device"
    case refreshValues = "refresh_values"
    case rebuildRoutes = "rebuild_routes"
    case nodeStatistics = "node_statistics"
    /// Manage access, for a device with a lock: `dialog-zwave_js-credential-manage`.
    case manageCredentials = "manage_credentials"
    case updateFirmware = "update_firmware"
    /// The controller's: `dialog-zwave_js-hard-reset-controller`.
    case hardResetController = "hard_reset_controller"
    /// Removes the device from the network (`dialog-zwave_js-remove-node`).
    case remove
    /// Takes a device SmartStart still waits for off the list, after asking.
    case unprovision

    /// Whether the frontend draws the action as a warning, which the device page lists last.
    public var isWarning: Bool {
        self == .remove || self == .unprovision
    }

    /// The actions a device is offered, in the order the device's page lists them (the
    /// integration's order, the warnings moved to the end).
    ///
    /// - Parameters:
    ///   - node: what `zwave_js/node_status` says of the device; `nil` when it says nothing, and
    ///     nothing is offered.
    ///   - isWaitingProvisioning: whether the device is a SmartStart entry that has not been
    ///     included yet (it has no node), which can only be removed.
    ///   - hasLock: whether the device has a lock entity.
    ///   - isAnyFirmwareUpdateInProgress: whether the network is updating some device over the air.
    ///   - isNodeFirmwareUpdateInProgress: whether this device is being updated.
    public static func actions(
        node: ZWaveJSNode?,
        isWaitingProvisioning: Bool = false,
        hasLock: Bool = false,
        isAnyFirmwareUpdateInProgress: Bool = false,
        isNodeFirmwareUpdateInProgress: Bool = false
    ) -> [ZWaveJSDeviceAction] {
        if isWaitingProvisioning {
            return [.unprovision]
        }
        guard let node else {
            return []
        }
        var actions: [ZWaveJSDeviceAction] = [.deviceConfig]
        if !node.isControllerNode {
            actions += [.reinterview, .refreshValues, .rebuildRoutes, .nodeStatistics, .remove]
            if hasLock {
                actions.append(.manageCredentials)
            }
        }
        if node.isReady, node.isControllerNode || node.hasFirmwareUpdateCC {
            if !isAnyFirmwareUpdateInProgress || isNodeFirmwareUpdateInProgress {
                actions.append(.updateFirmware)
            }
            if node.isControllerNode {
                actions.insert(.addNode, at: 0)
                actions.append(.hardResetController)
            }
        }
        return actions.filter { !$0.isWarning } + actions.filter(\.isWarning)
    }

    /// The address the action goes to, for the one that goes somewhere.
    public func address(deviceId: String, entryId: String) -> String? {
        self == .deviceConfig ? "/config/zwave_js/node_config/\(deviceId)?config_entry=\(entryId)" : nil
    }
}
