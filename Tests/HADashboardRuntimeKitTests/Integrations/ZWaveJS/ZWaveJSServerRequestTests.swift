import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the Z-Wave panel sends the server, field by field, as the frontend's `data/zwave_js.ts`
/// sends it.
struct ZWaveJSServerRequestTests {
    private func command(_ request: ZWaveJSServerRequest) -> HADashboardValue? {
        request.message.webSocketMessage
    }

    @Test func requestsAboutANetworkNameItsEntry() {
        let expected: [(ZWaveJSServerRequest, String)] = [
            (.networkStatus(entryId: "e1"), "zwave_js/network_status"),
            (.networkNeighbors(entryId: "e1"), "zwave_js/network_neighbors"),
            (.dataCollectionStatus(entryId: "e1"), "zwave_js/data_collection_status"),
            (.provisioningEntries(entryId: "e1"), "zwave_js/get_provisioning_entries"),
            (.stopInclusion(entryId: "e1"), "zwave_js/stop_inclusion"),
            (.stopExclusion(entryId: "e1"), "zwave_js/stop_exclusion"),
            (.beginRebuildingRoutes(entryId: "e1"), "zwave_js/begin_rebuilding_routes"),
            (.stopRebuildingRoutes(entryId: "e1"), "zwave_js/stop_rebuilding_routes"),
            (.isAnyOTAFirmwareUpdateInProgress(entryId: "e1"), "zwave_js/is_any_ota_firmware_update_in_progress"),
            (.hardResetController(entryId: "e1"), "zwave_js/hard_reset_controller"),
            (.logConfig(entryId: "e1"), "zwave_js/get_log_config"),
            (.cancelSecureBootstrapS2(entryId: "e1"), "zwave_js/cancel_secure_bootstrap_s2"),
        ]
        for (request, type) in expected {
            #expect(command(request) == ["type": .string(type), "entry_id": "e1"])
        }
    }

    @Test func requestsAboutADeviceNameIt() {
        let expected: [(ZWaveJSServerRequest, String)] = [
            (.networkStatusOfDevice(deviceId: "d1"), "zwave_js/network_status"),
            (.nodeStatus(deviceId: "d1"), "zwave_js/node_status"),
            (.nodeCapabilities(deviceId: "d1"), "zwave_js/node_capabilities"),
            (.nodeMetadata(deviceId: "d1"), "zwave_js/node_metadata"),
            (.nodeAlerts(deviceId: "d1"), "zwave_js/node_alerts"),
            (.configParameters(deviceId: "d1"), "zwave_js/get_config_parameters"),
            (.refreshNodeValues(deviceId: "d1"), "zwave_js/refresh_node_values"),
            (.rebuildNodeRoutes(deviceId: "d1"), "zwave_js/rebuild_node_routes"),
            (.isNodeFirmwareUpdateInProgress(deviceId: "d1"), "zwave_js/is_node_firmware_update_in_progress"),
            (.nodeFirmwareUpdateCapabilities(deviceId: "d1"), "zwave_js/get_node_firmware_update_capabilities"),
            (.abortFirmwareUpdate(deviceId: "d1"), "zwave_js/abort_firmware_update"),
        ]
        for (request, type) in expected {
            #expect(command(request) == ["type": .string(type), "device_id": "d1"])
        }
    }

    @Test func theDataCollectionPreferenceIsSent() {
        #expect(command(.setDataCollectionPreference(entryId: "e1", optedIn: true)) == [
            "type": "zwave_js/update_data_collection_preference", "entry_id": "e1", "opted_in": true,
        ])
    }

    @Test func securityClassesAreGrantedByNumber() {
        #expect(command(.grantSecurityClasses(
            entryId: "e1",
            securityClasses: [.s2AccessControl, .s2Authenticated, .s0Legacy],
            clientSideAuth: false
        )) == [
            "type": "zwave_js/grant_security_classes", "entry_id": "e1", "securityClasses": [2, 1, 7],
            "clientSideAuth": false,
        ])
        // Without a say on client side authentication, the field is left out.
        #expect(command(.grantSecurityClasses(entryId: "e1", securityClasses: [], clientSideAuth: nil)) == [
            "type": "zwave_js/grant_security_classes", "entry_id": "e1", "securityClasses": [],
        ])
    }

    @Test func aQRCodeIsParsedFromItsText() {
        #expect(command(.tryParseDSKFromQRCode(entryId: "e1", qrCodeString: "9001")) == [
            "type": "zwave_js/try_parse_dsk_from_qr_code_string", "entry_id": "e1", "qr_code_string": "9001",
        ])
        #expect(command(.parseQRCode(entryId: "e1", qrCodeString: "9001")) == [
            "type": "zwave_js/parse_qr_code_string", "entry_id": "e1", "qr_code_string": "9001",
        ])
    }

    @Test func thePINIsSentOrFalse() {
        #expect(command(.validateDSKAndEnterPIN(entryId: "e1", pin: "12345")) == [
            "type": "zwave_js/validate_dsk_and_enter_pin", "entry_id": "e1", "pin": "12345",
        ])
        #expect(command(.validateDSKAndEnterPIN(entryId: "e1", pin: nil)) == [
            "type": "zwave_js/validate_dsk_and_enter_pin", "entry_id": "e1", "pin": false,
        ])
    }

    @Test func aFeatureIsAskedForByNumber() {
        #expect(command(.supportsFeature(entryId: "e1", feature: .smartStart)) == [
            "type": "zwave_js/supports_feature", "entry_id": "e1", "feature": 0,
        ])
    }

    @Test func aDeviceIsLookedUpByItsProduct() {
        #expect(command(.lookupDevice(
            entryId: "e1",
            manufacturerId: 134,
            productType: 3,
            productId: 100,
            applicationVersion: "1.20"
        )) == [
            "type": "zwave_js/lookup_device", "entry_id": "e1", "manufacturerId": 134, "productType": 3,
            "productId": 100, "applicationVersion": "1.20",
        ])
        #expect(command(.lookupDevice(
            entryId: "e1",
            manufacturerId: 134,
            productType: 3,
            productId: 100,
            applicationVersion: nil
        )) == [
            "type": "zwave_js/lookup_device", "entry_id": "e1", "manufacturerId": 134, "productType": 3,
            "productId": 100,
        ])
    }

    @Test func aSmartStartDeviceIsProvisionedWithWhatItsCodeSaid() {
        let information: HADashboardValue = ["version": 1, "dsk": "11111-22222", "securityClasses": [0, 1], "status": 0]
        #expect(command(.provisionSmartStartNode(
            entryId: "e1",
            qrProvisioningInformation: information,
            protocol: .zwaveLongRange,
            deviceName: "Door sensor",
            areaId: "hall"
        )) == [
            "type": "zwave_js/provision_smart_start_node", "entry_id": "e1",
            "qr_provisioning_information": information, "protocol": 1, "device_name": "Door sensor",
            "area_id": "hall",
        ])
        #expect(command(.provisionSmartStartNode(
            entryId: "e1",
            qrProvisioningInformation: information,
            protocol: nil,
            deviceName: nil,
            areaId: nil
        )) == [
            "type": "zwave_js/provision_smart_start_node", "entry_id": "e1",
            "qr_provisioning_information": information,
        ])
    }

    @Test func aDeviceIsUnprovisionedByItsKeyOrItsNode() {
        #expect(command(.unprovisionSmartStartNode(entryId: "e1", dsk: "11111-22222", nodeId: nil)) == [
            "type": "zwave_js/unprovision_smart_start_node", "entry_id": "e1", "dsk": "11111-22222",
        ])
        #expect(command(.unprovisionSmartStartNode(entryId: "e1", dsk: nil, nodeId: 12)) == [
            "type": "zwave_js/unprovision_smart_start_node", "entry_id": "e1", "node_id": 12,
        ])
    }

    @Test func aParameterIsSetWithItsBitmaskWhenItHasOne() {
        #expect(command(.setConfigParameter(deviceId: "d1", property: 3, endpoint: 0, value: 10, propertyKey: nil)) == [
            "type": "zwave_js/set_config_parameter", "device_id": "d1", "property": 3, "endpoint": 0, "value": 10,
        ])
        #expect(command(.setConfigParameter(deviceId: "d1", property: 3, endpoint: 1, value: 1, propertyKey: 255)) == [
            "type": "zwave_js/set_config_parameter", "device_id": "d1", "property": 3, "endpoint": 1, "value": 1,
            "property_key": 255,
        ])
    }

    @Test func aRawParameterIsReadAndSet() {
        #expect(command(.setRawConfigParameter(
            deviceId: "d1",
            property: 40,
            value: -2,
            valueSize: 2,
            valueFormat: 0
        )) == [
            "type": "zwave_js/set_raw_config_parameter", "device_id": "d1", "property": 40, "value": -2,
            "value_size": 2, "value_format": 0,
        ])
        #expect(command(.rawConfigParameter(deviceId: "d1", property: 40)) == [
            "type": "zwave_js/get_raw_config_parameter", "device_id": "d1", "property": 40,
        ])
    }

    @Test func aCommandClassMethodIsInvoked() {
        #expect(command(ZWaveJSConfigParameter.resetAllRequest(deviceId: "d1")) == [
            "type": "zwave_js/invoke_cc_api", "device_id": "d1", "command_class": 112, "method_name": "resetAll",
            "parameters": [], "wait_for_result": true,
        ])
        #expect(command(.invokeCCApi(
            deviceId: "d1",
            commandClass: 99,
            endpoint: 2,
            methodName: "set",
            parameters: [1, "1234"],
            waitForResult: nil
        )) == [
            "type": "zwave_js/invoke_cc_api", "device_id": "d1", "command_class": 99, "endpoint": 2,
            "method_name": "set", "parameters": [1, "1234"],
        ])
    }

    @Test func oneCommandClassIsRefreshed() {
        #expect(command(.refreshNodeCCValues(deviceId: "d1", commandClassId: 37)) == [
            "type": "zwave_js/refresh_node_cc_values", "device_id": "d1", "command_class_id": 37,
        ])
    }

    @Test func theLogLevelIsSetInAConfig() {
        #expect(command(.setLogLevel(entryId: "e1", level: .verbose)) == [
            "type": "zwave_js/update_log_config", "entry_id": "e1", "config": ["level": "verbose"],
        ])
    }

    @Test func aFirmwareIsUploadedOverREST() {
        #expect(ZWaveJSServerRequest.uploadFirmware(deviceId: "d1", target: 1).message == .rest(
            method: .post,
            path: "/api/zwave_js/firmware/upload/d1",
            body: ["target": "1"]
        ))
        #expect(ZWaveJSServerRequest.uploadFirmware(deviceId: "d1", target: nil).message == .rest(
            method: .post,
            path: "/api/zwave_js/firmware/upload/d1",
            body: nil
        ))
    }

    @Test func readingChangesNothing() {
        let readings: [ZWaveJSServerRequest] = [
            .networkStatus(entryId: "e"), .networkStatusOfDevice(deviceId: "d"), .dataCollectionStatus(entryId: "e"),
            .provisioningEntries(entryId: "e"), .tryParseDSKFromQRCode(entryId: "e", qrCodeString: "9"),
            .supportsFeature(entryId: "e", feature: .smartStart), .parseQRCode(entryId: "e", qrCodeString: "9"),
            .lookupDevice(entryId: "e", manufacturerId: 1, productType: 1, productId: 1, applicationVersion: nil),
            .nodeStatus(deviceId: "d"), .nodeCapabilities(deviceId: "d"), .nodeMetadata(deviceId: "d"),
            .nodeAlerts(deviceId: "d"), .configParameters(deviceId: "d"), .rawConfigParameter(deviceId: "d", property: 1),
            .isNodeFirmwareUpdateInProgress(deviceId: "d"), .isAnyOTAFirmwareUpdateInProgress(entryId: "e"),
            .nodeFirmwareUpdateCapabilities(deviceId: "d"), .logConfig(entryId: "e"),
        ]
        for request in readings {
            #expect(!request.changesServer)
            #expect(!request.isDestructive)
        }
    }

    @Test func whatActsChangesTheServer() {
        let acting: [ZWaveJSServerRequest] = [
            .networkNeighbors(entryId: "e"), .setDataCollectionPreference(entryId: "e", optedIn: false),
            .stopInclusion(entryId: "e"), .stopExclusion(entryId: "e"),
            .grantSecurityClasses(entryId: "e", securityClasses: [], clientSideAuth: nil),
            .validateDSKAndEnterPIN(entryId: "e", pin: nil),
            .provisionSmartStartNode(entryId: "e", qrProvisioningInformation: [:], protocol: nil, deviceName: nil, areaId: nil),
            .setConfigParameter(deviceId: "d", property: 1, endpoint: 0, value: 1, propertyKey: nil),
            .setRawConfigParameter(deviceId: "d", property: 1, value: 1, valueSize: 1, valueFormat: 0),
            .invokeCCApi(deviceId: "d", commandClass: 1, endpoint: nil, methodName: "m", parameters: [], waitForResult: nil),
            .refreshNodeValues(deviceId: "d"), .refreshNodeCCValues(deviceId: "d", commandClassId: 1),
            .rebuildNodeRoutes(deviceId: "d"), .beginRebuildingRoutes(entryId: "e"), .stopRebuildingRoutes(entryId: "e"),
            .setLogLevel(entryId: "e", level: .info), .cancelSecureBootstrapS2(entryId: "e"),
        ]
        for request in acting {
            #expect(request.changesServer)
            #expect(!request.isDestructive)
        }
    }

    @Test func whatCannotBeTakenBackIsDestructive() {
        let destructive: [ZWaveJSServerRequest] = [
            .hardResetController(entryId: "e"), .unprovisionSmartStartNode(entryId: "e", dsk: "1", nodeId: nil),
            .uploadFirmware(deviceId: "d", target: nil), .abortFirmwareUpdate(deviceId: "d"),
        ]
        for request in destructive {
            #expect(request.changesServer)
            #expect(request.isDestructive)
        }
    }

    @Test func theUmbrellaForwards() {
        let request = IntegrationsServerRequest.zwaveJS(.hardResetController(entryId: "e1"))
        #expect(request.message == .command(type: "zwave_js/hard_reset_controller", data: ["entry_id": "e1"]))
        #expect(request.changesServer)
        #expect(request.isDestructive)
    }
}
