import Foundation

/// What the Z-Wave panel reads from the server or asks it to do, one case per call of the
/// frontend's `data/zwave_js.ts`, with the fields the frontend sends. A field the frontend leaves
/// `undefined` is left out.
public enum ZWaveJSServerRequest: IntegrationPanelRequest {
    /// `zwave_js/network_status` of a config entry: the client, the controller and its nodes.
    case networkStatus(entryId: String)
    /// `zwave_js/network_status` of the network a device is on.
    case networkStatusOfDevice(deviceId: String)
    /// `zwave_js/network_neighbors`: the nodes each node reaches directly. Asking turns the
    /// adapter's radio off for a moment.
    case networkNeighbors(entryId: String)
    /// `zwave_js/data_collection_status`.
    case dataCollectionStatus(entryId: String)
    /// `zwave_js/update_data_collection_preference`.
    case setDataCollectionPreference(entryId: String, optedIn: Bool)
    /// `zwave_js/get_provisioning_entries`: the devices SmartStart waits for.
    case provisioningEntries(entryId: String)
    /// `zwave_js/stop_inclusion`.
    case stopInclusion(entryId: String)
    /// `zwave_js/stop_exclusion`.
    case stopExclusion(entryId: String)
    /// `zwave_js/grant_security_classes`: the answer to what an included device asked for.
    case grantSecurityClasses(entryId: String, securityClasses: [ZWaveJSSecurityClass], clientSideAuth: Bool?)
    /// `zwave_js/try_parse_dsk_from_qr_code_string`.
    case tryParseDSKFromQRCode(entryId: String, qrCodeString: String)
    /// `zwave_js/validate_dsk_and_enter_pin`: the PIN, or `false` when there is none to give.
    case validateDSKAndEnterPIN(entryId: String, pin: String?)
    /// `zwave_js/supports_feature`.
    case supportsFeature(entryId: String, feature: ZWaveJSFeature)
    /// `zwave_js/parse_qr_code_string`: what a device's QR code says of it.
    case parseQRCode(entryId: String, qrCodeString: String)
    /// `zwave_js/lookup_device`: the device database's entry for a product.
    case lookupDevice(
        entryId: String,
        manufacturerId: Int,
        productType: Int,
        productId: Int,
        applicationVersion: String?
    )
    /// `zwave_js/provision_smart_start_node`: has SmartStart wait for a device, with what its QR
    /// code said of it as the server parsed it.
    case provisionSmartStartNode(
        entryId: String,
        qrProvisioningInformation: HADashboardValue,
        protocol: ZWaveJSProtocol?,
        deviceName: String?,
        areaId: String?
    )
    /// `zwave_js/unprovision_smart_start_node`, by the entry's DSK or its node.
    case unprovisionSmartStartNode(entryId: String, dsk: String?, nodeId: Int?)
    /// `zwave_js/node_status`.
    case nodeStatus(deviceId: String)
    /// `zwave_js/node_capabilities`: the command classes of each endpoint.
    case nodeCapabilities(deviceId: String)
    /// `zwave_js/node_metadata`: the device database's instructions for the device.
    case nodeMetadata(deviceId: String)
    /// `zwave_js/node_alerts`: the device database's comments on the device.
    case nodeAlerts(deviceId: String)
    /// `zwave_js/get_config_parameters`.
    case configParameters(deviceId: String)
    /// `zwave_js/set_config_parameter`.
    case setConfigParameter(deviceId: String, property: Int, endpoint: Int, value: Int, propertyKey: Int?)
    /// `zwave_js/set_raw_config_parameter`: a parameter the device database does not know.
    case setRawConfigParameter(deviceId: String, property: Int, value: Int, valueSize: Int, valueFormat: Int)
    /// `zwave_js/get_raw_config_parameter`.
    case rawConfigParameter(deviceId: String, property: Int)
    /// `zwave_js/invoke_cc_api`: a method of a command class' API, with its parameters.
    case invokeCCApi(
        deviceId: String,
        commandClass: Int,
        endpoint: Int?,
        methodName: String,
        parameters: [HADashboardValue],
        waitForResult: Bool?
    )
    /// `zwave_js/refresh_node_values`: asks the device to report every value.
    case refreshNodeValues(deviceId: String)
    /// `zwave_js/refresh_node_cc_values`: asks the device to report one command class' values.
    case refreshNodeCCValues(deviceId: String, commandClassId: Int)
    /// `zwave_js/rebuild_node_routes`.
    case rebuildNodeRoutes(deviceId: String)
    /// `zwave_js/begin_rebuilding_routes`: the whole network's.
    case beginRebuildingRoutes(entryId: String)
    /// `zwave_js/stop_rebuilding_routes`.
    case stopRebuildingRoutes(entryId: String)
    /// `zwave_js/is_node_firmware_update_in_progress`.
    case isNodeFirmwareUpdateInProgress(deviceId: String)
    /// `zwave_js/is_any_ota_firmware_update_in_progress`.
    case isAnyOTAFirmwareUpdateInProgress(entryId: String)
    /// `zwave_js/get_node_firmware_update_capabilities`.
    case nodeFirmwareUpdateCapabilities(deviceId: String)
    /// `POST /api/zwave_js/firmware/upload/<device>`: uploads a firmware file and begins the
    /// update. The frontend sends a form (`multipart/form-data`) with the `file` and, when one was
    /// chosen, the `target` as text; the body here holds the target only, the file is the host's
    /// to attach.
    case uploadFirmware(deviceId: String, target: Int?)
    /// `zwave_js/abort_firmware_update`.
    case abortFirmwareUpdate(deviceId: String)
    /// `zwave_js/hard_reset_controller`: resets the adapter to factory settings. Answers the id
    /// of the controller's new device.
    case hardResetController(entryId: String)
    /// `zwave_js/get_log_config`.
    case logConfig(entryId: String)
    /// `zwave_js/update_log_config` with a `level`.
    case setLogLevel(entryId: String, level: ZWaveJSLogLevel)
    /// `zwave_js/cancel_secure_bootstrap_s2`.
    case cancelSecureBootstrapS2(entryId: String)

    public var message: IntegrationServerMessage {
        if case let .uploadFirmware(deviceId, target) = self {
            return .rest(
                method: .post,
                path: "/api/zwave_js/firmware/upload/\(deviceId)",
                body: target.map { ["target": .string(String($0))] }
            )
        }
        return .command(type: "zwave_js/\(command)", data: Self.object(fields))
    }

    /// The command's name after `zwave_js/`.
    private var command: String {
        switch self {
        case .networkStatus, .networkStatusOfDevice: "network_status"
        case .networkNeighbors: "network_neighbors"
        case .dataCollectionStatus: "data_collection_status"
        case .setDataCollectionPreference: "update_data_collection_preference"
        case .provisioningEntries: "get_provisioning_entries"
        case .stopInclusion: "stop_inclusion"
        case .stopExclusion: "stop_exclusion"
        case .grantSecurityClasses: "grant_security_classes"
        case .tryParseDSKFromQRCode: "try_parse_dsk_from_qr_code_string"
        case .validateDSKAndEnterPIN: "validate_dsk_and_enter_pin"
        case .supportsFeature: "supports_feature"
        case .parseQRCode: "parse_qr_code_string"
        case .lookupDevice: "lookup_device"
        case .provisionSmartStartNode: "provision_smart_start_node"
        case .unprovisionSmartStartNode: "unprovision_smart_start_node"
        case .nodeStatus: "node_status"
        case .nodeCapabilities: "node_capabilities"
        case .nodeMetadata: "node_metadata"
        case .nodeAlerts: "node_alerts"
        case .configParameters: "get_config_parameters"
        case .setConfigParameter: "set_config_parameter"
        case .setRawConfigParameter: "set_raw_config_parameter"
        case .rawConfigParameter: "get_raw_config_parameter"
        case .invokeCCApi: "invoke_cc_api"
        case .refreshNodeValues: "refresh_node_values"
        case .refreshNodeCCValues: "refresh_node_cc_values"
        case .rebuildNodeRoutes: "rebuild_node_routes"
        case .beginRebuildingRoutes: "begin_rebuilding_routes"
        case .stopRebuildingRoutes: "stop_rebuilding_routes"
        case .isNodeFirmwareUpdateInProgress: "is_node_firmware_update_in_progress"
        case .isAnyOTAFirmwareUpdateInProgress: "is_any_ota_firmware_update_in_progress"
        case .nodeFirmwareUpdateCapabilities: "get_node_firmware_update_capabilities"
        case .uploadFirmware: "firmware/upload"
        case .abortFirmwareUpdate: "abort_firmware_update"
        case .hardResetController: "hard_reset_controller"
        case .logConfig: "get_log_config"
        case .setLogLevel: "update_log_config"
        case .cancelSecureBootstrapS2: "cancel_secure_bootstrap_s2"
        }
    }

    /// The fields sent besides the type; a `nil` one is left out, as an `undefined` one is.
    private var fields: [(String, HADashboardValue?)] {
        switch self {
        case let .networkStatus(entryId), let .networkNeighbors(entryId), let .dataCollectionStatus(entryId),
             let .provisioningEntries(entryId), let .stopInclusion(entryId), let .stopExclusion(entryId),
             let .beginRebuildingRoutes(entryId), let .stopRebuildingRoutes(entryId),
             let .isAnyOTAFirmwareUpdateInProgress(entryId), let .hardResetController(entryId),
             let .logConfig(entryId), let .cancelSecureBootstrapS2(entryId):
            [("entry_id", .string(entryId))]
        case let .networkStatusOfDevice(deviceId), let .nodeStatus(deviceId), let .nodeCapabilities(deviceId),
             let .nodeMetadata(deviceId), let .nodeAlerts(deviceId), let .configParameters(deviceId),
             let .refreshNodeValues(deviceId), let .rebuildNodeRoutes(deviceId),
             let .isNodeFirmwareUpdateInProgress(deviceId), let .nodeFirmwareUpdateCapabilities(deviceId),
             let .abortFirmwareUpdate(deviceId):
            [("device_id", .string(deviceId))]
        case let .setDataCollectionPreference(entryId, optedIn):
            [("entry_id", .string(entryId)), ("opted_in", .bool(optedIn))]
        case let .grantSecurityClasses(entryId, securityClasses, clientSideAuth):
            [
                ("entry_id", .string(entryId)),
                ("securityClasses", .array(securityClasses.map { .number(Double($0.rawValue)) })),
                ("clientSideAuth", clientSideAuth.map(HADashboardValue.bool)),
            ]
        case let .tryParseDSKFromQRCode(entryId, qrCodeString), let .parseQRCode(entryId, qrCodeString):
            [("entry_id", .string(entryId)), ("qr_code_string", .string(qrCodeString))]
        case let .validateDSKAndEnterPIN(entryId, pin):
            [("entry_id", .string(entryId)), ("pin", pin.map(HADashboardValue.string) ?? .bool(false))]
        case let .supportsFeature(entryId, feature):
            [("entry_id", .string(entryId)), ("feature", .number(Double(feature.rawValue)))]
        case let .lookupDevice(entryId, manufacturerId, productType, productId, applicationVersion):
            [
                ("entry_id", .string(entryId)),
                ("manufacturerId", .number(Double(manufacturerId))),
                ("productType", .number(Double(productType))),
                ("productId", .number(Double(productId))),
                ("applicationVersion", applicationVersion.map(HADashboardValue.string)),
            ]
        case let .provisionSmartStartNode(entryId, information, networkProtocol, deviceName, areaId):
            [
                ("entry_id", .string(entryId)),
                ("qr_provisioning_information", information),
                ("protocol", networkProtocol.map { .number(Double($0.rawValue)) }),
                ("device_name", deviceName.map(HADashboardValue.string)),
                ("area_id", areaId.map(HADashboardValue.string)),
            ]
        case let .unprovisionSmartStartNode(entryId, dsk, nodeId):
            [
                ("entry_id", .string(entryId)),
                ("dsk", dsk.map(HADashboardValue.string)),
                ("node_id", nodeId.map { .number(Double($0)) }),
            ]
        case let .setConfigParameter(deviceId, property, endpoint, value, propertyKey):
            [
                ("device_id", .string(deviceId)),
                ("property", .number(Double(property))),
                ("endpoint", .number(Double(endpoint))),
                ("value", .number(Double(value))),
                ("property_key", propertyKey.map { .number(Double($0)) }),
            ]
        case let .setRawConfigParameter(deviceId, property, value, valueSize, valueFormat):
            [
                ("device_id", .string(deviceId)),
                ("property", .number(Double(property))),
                ("value", .number(Double(value))),
                ("value_size", .number(Double(valueSize))),
                ("value_format", .number(Double(valueFormat))),
            ]
        case let .rawConfigParameter(deviceId, property):
            [("device_id", .string(deviceId)), ("property", .number(Double(property)))]
        case let .invokeCCApi(deviceId, commandClass, endpoint, methodName, parameters, waitForResult):
            [
                ("device_id", .string(deviceId)),
                ("command_class", .number(Double(commandClass))),
                ("endpoint", endpoint.map { .number(Double($0)) }),
                ("method_name", .string(methodName)),
                ("parameters", .array(parameters)),
                ("wait_for_result", waitForResult.map(HADashboardValue.bool)),
            ]
        case let .refreshNodeCCValues(deviceId, commandClassId):
            [("device_id", .string(deviceId)), ("command_class_id", .number(Double(commandClassId)))]
        case let .setLogLevel(entryId, level):
            [("entry_id", .string(entryId)), ("config", ["level": .string(level.rawValue)])]
        case .uploadFirmware:
            []
        }
    }

    /// An object of the fields that have a value.
    static func object(_ fields: [(String, HADashboardValue?)]) -> HADashboardValue {
        var object: [String: HADashboardValue] = [:]
        for (name, value) in fields {
            if let value {
                object[name] = value
            }
        }
        return .object(object)
    }

    public var changesServer: Bool {
        switch self {
        case .networkStatus, .networkStatusOfDevice, .dataCollectionStatus, .provisioningEntries,
             .tryParseDSKFromQRCode, .supportsFeature, .parseQRCode, .lookupDevice, .nodeStatus, .nodeCapabilities,
             .nodeMetadata, .nodeAlerts, .configParameters, .rawConfigParameter, .isNodeFirmwareUpdateInProgress,
             .isAnyOTAFirmwareUpdateInProgress, .nodeFirmwareUpdateCapabilities, .logConfig:
            false
        // Reading the neighbours turns the adapter's radio off while it answers.
        case .networkNeighbors:
            true
        case .setDataCollectionPreference, .stopInclusion, .stopExclusion, .grantSecurityClasses,
             .validateDSKAndEnterPIN, .provisionSmartStartNode, .unprovisionSmartStartNode, .setConfigParameter,
             .setRawConfigParameter, .invokeCCApi, .refreshNodeValues, .refreshNodeCCValues, .rebuildNodeRoutes,
             .beginRebuildingRoutes, .stopRebuildingRoutes, .uploadFirmware, .abortFirmwareUpdate,
             .hardResetController, .setLogLevel, .cancelSecureBootstrapS2:
            true
        }
    }

    public var isDestructive: Bool {
        switch self {
        // The adapter forgets every device; a provisioned device is forgotten (and, when it was
        // included, removed from Home Assistant); a firmware that does not fit bricks the device,
        // and so can stopping an update halfway.
        case .hardResetController, .unprovisionSmartStartNode, .uploadFirmware, .abortFirmwareUpdate:
            true
        default:
            false
        }
    }
}
