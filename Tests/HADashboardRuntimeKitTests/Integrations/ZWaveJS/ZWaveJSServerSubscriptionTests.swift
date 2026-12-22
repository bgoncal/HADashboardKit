import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the Z-Wave panel subscribes to, field by field, as the frontend sends it.
struct ZWaveJSServerSubscriptionTests {
    private func command(_ subscription: ZWaveJSServerSubscription) -> HADashboardValue? {
        subscription.message.webSocketMessage
    }

    @Test func anInclusionIsStartedWithItsStrategy() {
        // `subscribeAddZwaveNode` with nothing but the entry: the default strategy.
        #expect(command(.addNode(entryId: "e1")) == [
            "type": "zwave_js/add_node", "entry_id": "e1", "inclusion_strategy": 0,
        ])
        #expect(command(.addNode(entryId: "e1", inclusionStrategy: .insecure)) == [
            "type": "zwave_js/add_node", "entry_id": "e1", "inclusion_strategy": 2,
        ])
        #expect(command(.addNode(entryId: "e1", inclusionStrategy: .securityS2, dsk: "11111-22222")) == [
            "type": "zwave_js/add_node", "entry_id": "e1", "inclusion_strategy": 4, "dsk": "11111-22222",
        ])
        let information: HADashboardValue = ["version": 0, "dsk": "11111-22222"]
        #expect(command(.addNode(
            entryId: "e1",
            inclusionStrategy: .securityS2,
            qrProvisioningInformation: information
        )) == [
            "type": "zwave_js/add_node", "entry_id": "e1", "inclusion_strategy": 4,
            "qr_provisioning_information": information,
        ])
        #expect(command(.addNode(
            entryId: "e1",
            qrCodeString: "900132",
            plannedProvisioningEntry: ["dsk": "1", "securityClasses": [1]]
        )) == [
            "type": "zwave_js/add_node", "entry_id": "e1", "inclusion_strategy": 0, "qr_code_string": "900132",
            "planned_provisioning_entry": ["dsk": "1", "securityClasses": [1]],
        ])
    }

    @Test func subscriptionsAboutANetworkNameItsEntry() {
        let expected: [(ZWaveJSServerSubscription, String)] = [
            (.removeNode(entryId: "e1"), "zwave_js/remove_node"),
            (.newDevices(entryId: "e1"), "zwave_js/subscribe_new_devices"),
            (.rebuildRoutesProgress(entryId: "e1"), "zwave_js/subscribe_rebuild_routes_progress"),
            (.controllerStatistics(entryId: "e1"), "zwave_js/subscribe_controller_statistics"),
            (.s2Inclusion(entryId: "e1"), "zwave_js/subscribe_s2_inclusion"),
            (.backupNVM(entryId: "e1"), "zwave_js/backup_nvm"),
            (.logUpdates(entryId: "e1"), "zwave_js/subscribe_log_updates"),
        ]
        for (subscription, type) in expected {
            #expect(command(subscription) == ["type": .string(type), "entry_id": "e1"])
        }
    }

    @Test func subscriptionsAboutADeviceNameIt() {
        let expected: [(ZWaveJSServerSubscription, String)] = [
            (.removeFailedNode(deviceId: "d1"), "zwave_js/remove_failed_node"),
            (.nodeStatus(deviceId: "d1"), "zwave_js/subscribe_node_status"),
            (.configParameterUpdates(deviceId: "d1"), "zwave_js/subscribe_config_parameter_updates"),
            (.refreshNodeInfo(deviceId: "d1"), "zwave_js/refresh_node_info"),
            (.nodeStatistics(deviceId: "d1"), "zwave_js/subscribe_node_statistics"),
            (.firmwareUpdateStatus(deviceId: "d1"), "zwave_js/subscribe_firmware_update_status"),
        ]
        for (subscription, type) in expected {
            #expect(command(subscription) == ["type": .string(type), "device_id": "d1"])
        }
    }

    @Test func aBackupIsRestoredFromItsData() {
        #expect(command(.restoreNVM(entryId: "e1", data: "AAEC")) == [
            "type": "zwave_js/restore_nvm", "entry_id": "e1", "data": "AAEC",
        ])
    }

    @Test func followingChangesNothing() {
        let following: [ZWaveJSServerSubscription] = [
            .newDevices(entryId: "e"), .nodeStatus(deviceId: "d"), .configParameterUpdates(deviceId: "d"),
            .rebuildRoutesProgress(entryId: "e"), .controllerStatistics(entryId: "e"), .nodeStatistics(deviceId: "d"),
            .s2Inclusion(entryId: "e"), .firmwareUpdateStatus(deviceId: "d"), .logUpdates(entryId: "e"),
        ]
        for subscription in following {
            #expect(!subscription.changesServer)
            #expect(!subscription.isDestructive)
        }
    }

    @Test func whatStartsSomethingChangesTheServer() {
        for subscription in [
            ZWaveJSServerSubscription.addNode(entryId: "e"), .refreshNodeInfo(deviceId: "d"), .backupNVM(entryId: "e"),
        ] {
            #expect(subscription.changesServer)
            #expect(!subscription.isDestructive)
        }
    }

    @Test func removingAndRestoringAreDestructive() {
        for subscription in [
            ZWaveJSServerSubscription.removeNode(entryId: "e"), .removeFailedNode(deviceId: "d"),
            .restoreNVM(entryId: "e", data: ""),
        ] {
            #expect(subscription.changesServer)
            #expect(subscription.isDestructive)
        }
    }

    @Test func theUmbrellaForwards() {
        let subscription = IntegrationsServerSubscription.zwaveJS(.removeNode(entryId: "e1"))
        #expect(subscription.message == .command(type: "zwave_js/remove_node", data: ["entry_id": "e1"]))
        #expect(subscription.isDestructive)
    }
}
