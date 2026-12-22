import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What a device's page offers for a Zigbee or a Z-Wave device (`zha/device-actions.ts`,
/// `zwave_js/device-actions.ts`, `zwave_js/device-alerts.ts`).
struct IntegrationDeviceActionTests {
    // MARK: Zigbee

    private func zha(
        _ type: ZHADeviceType,
        power: String? = "Mains",
        isActiveCoordinator: Bool = false
    ) -> ZHADevice {
        ZHADevice(
            ieee: "00:0d:6f:00:0a:90:69:e7",
            name: "Device",
            deviceRegistryId: "reg-1",
            powerSource: power,
            deviceType: type,
            isActiveCoordinator: isActiveCoordinator
        )
    }

    @Test func aZigbeeRouterOnMainsIsOfferedEverything() {
        #expect(ZHADeviceAction.actions(for: zha(.router)) == [.reconfigure, .add, .manage, .viewNetwork, .remove])
    }

    @Test func aBatteryDeviceAddsNothingThroughItself() {
        let device = zha(.endDevice, power: "Battery or Unknown")
        #expect(ZHADeviceAction.actions(for: device) == [.reconfigure, .manage, .viewNetwork, .remove])
        #expect(ZHADeviceAction.actions(for: zha(.router, power: "Battery or Unknown"))
            == [.reconfigure, .manage, .viewNetwork, .remove])
    }

    @Test func theCoordinatorInUseIsNeitherReconfiguredNorRemoved() {
        #expect(ZHADeviceAction.actions(for: zha(.coordinator, isActiveCoordinator: true))
            == [.add, .manage, .viewNetwork])
    }

    @Test func aGreenPowerDeviceIsOnlyRemoved() {
        #expect(ZHADeviceAction.actions(for: zha(.greenPower, power: nil)) == [.remove])
    }

    @Test func theZigbeeAddressesAreOnesThePanelsRoutesRead() throws {
        let device = zha(.router)
        #expect(ZHADeviceAction.add.address(for: device) == "/config/zha/add/00:0d:6f:00:0a:90:69:e7")
        #expect(ZHADeviceAction.manage.address(for: device) == "/config/zha/device/00:0d:6f:00:0a:90:69:e7/clusters")
        #expect(ZHADeviceAction.viewNetwork.address(for: device) == "/config/zha/visualization/reg-1")
        #expect(ZHADeviceAction.reconfigure.address(for: device) == nil)
        #expect(ZHADeviceAction.remove.address(for: device) == nil)
        for action in [ZHADeviceAction.add, .manage, .viewNetwork] {
            let address = try #require(action.address(for: device))
            #expect(IntegrationsRoute(address: address) != nil, "\(address)")
        }
    }

    @Test func theZigbeeAddressIsReadFromTheRegistrysConnections() {
        #expect(ZHADeviceAction.ieee(in: [["mac", "aa:bb"], ["zigbee", "00:0d:6f:00:0a:90:69:e7"]])
            == "00:0d:6f:00:0a:90:69:e7")
        #expect(ZHADeviceAction.ieee(in: [["mac", "aa:bb"], ["zigbee"]]) == nil)
        #expect(ZHADeviceAction.ieee(in: []) == nil)
    }

    // MARK: Z-Wave

    @Test func aZWaveDeviceTheServerSaysNothingOfIsOfferedNothing() {
        #expect(ZWaveJSDeviceAction.actions(node: nil).isEmpty)
    }

    @Test func aDeviceSmartStartWaitsForIsOnlyRemoved() {
        #expect(ZWaveJSDeviceAction.actions(node: nil, isWaitingProvisioning: true) == [.unprovision])
        #expect(ZWaveJSDeviceAction.actions(node: ZWaveJSNode(nodeId: 5), isWaitingProvisioning: true)
            == [.unprovision])
    }

    @Test func aZWaveNodeIsOfferedItsDialogsWithRemoveLast() {
        let node = ZWaveJSNode(nodeId: 12)
        #expect(ZWaveJSDeviceAction.actions(node: node)
            == [.deviceConfig, .reinterview, .refreshValues, .rebuildRoutes, .nodeStatistics, .remove])
        // A lock adds its credentials, and a device that can be updated its firmware: both before
        // the warning.
        let updatable = ZWaveJSNode(nodeId: 12, hasFirmwareUpdateCC: true)
        #expect(ZWaveJSDeviceAction.actions(node: updatable, hasLock: true) == [
            .deviceConfig, .reinterview, .refreshValues, .rebuildRoutes, .nodeStatistics, .manageCredentials,
            .updateFirmware, .remove,
        ])
    }

    @Test func theFirmwareUpdateWaitsForAnotherDevicesToEnd() {
        let node = ZWaveJSNode(nodeId: 12, hasFirmwareUpdateCC: true)
        #expect(!ZWaveJSDeviceAction.actions(node: node, isAnyFirmwareUpdateInProgress: true).contains(.updateFirmware))
        #expect(ZWaveJSDeviceAction.actions(
            node: node,
            isAnyFirmwareUpdateInProgress: true,
            isNodeFirmwareUpdateInProgress: true
        ).contains(.updateFirmware))
        // A device that is not ready is not asked about its firmware at all.
        let notReady = ZWaveJSNode(nodeId: 12, isReady: false, hasFirmwareUpdateCC: true)
        #expect(!ZWaveJSDeviceAction.actions(node: notReady).contains(.updateFirmware))
    }

    @Test func theControllerAddsDevicesAndIsReset() {
        let controller = ZWaveJSNode(nodeId: 1, isControllerNode: true)
        #expect(ZWaveJSDeviceAction.actions(node: controller, hasLock: true)
            == [.addNode, .deviceConfig, .updateFirmware, .hardResetController])
        let notReady = ZWaveJSNode(nodeId: 1, isReady: false, isControllerNode: true)
        #expect(ZWaveJSDeviceAction.actions(node: notReady) == [.deviceConfig])
    }

    @Test func theZWaveAddressIsOneThePanelsRoutesRead() throws {
        let address = try #require(ZWaveJSDeviceAction.deviceConfig.address(deviceId: "dev-1", entryId: "01ZW"))
        #expect(address == "/config/zwave_js/node_config/dev-1?config_entry=01ZW")
        #expect(IntegrationsRoute(address: address) != nil)
        #expect(ZWaveJSDeviceAction.remove.address(deviceId: "dev-1", entryId: "01ZW") == nil)
    }

    @Test func theAlertsAreTheCustomConfigurationThenTheDatabasesComments() {
        let comments = [ZWaveJSNodeComment(level: .warning, text: "Needs a firmware update")]
        #expect(ZWaveJSDeviceAlerts.alerts(from: nil, customConfiguration: "Custom").isEmpty)
        #expect(ZWaveJSDeviceAlerts.alerts(
            from: ZWaveJSNodeAlerts(comments: comments, isEmbedded: true),
            customConfiguration: "Custom"
        ) == comments)
        #expect(ZWaveJSDeviceAlerts.alerts(
            from: ZWaveJSNodeAlerts(comments: comments, isEmbedded: false),
            customConfiguration: "Custom"
        ) == [ZWaveJSNodeComment(level: .info, text: "Custom")] + comments)
        #expect(ZWaveJSDeviceAlerts.alerts(from: ZWaveJSNodeAlerts(), customConfiguration: "Custom").isEmpty)
    }
}
