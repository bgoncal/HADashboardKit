import Foundation

/// What the Z-Wave panel follows on the server, one case per subscription of the frontend's
/// `data/zwave_js.ts` (and the one `dialog-zwave_js-remove-node` opens itself), with the fields
/// the frontend sends. A field the frontend leaves `undefined` is left out.
///
/// Several of them start something when they are opened: an inclusion, an exclusion, an
/// interview, a backup, a restore.
public enum ZWaveJSServerSubscription: IntegrationPanelSubscription {
    /// `zwave_js/add_node`: starts an inclusion and follows it. Closing it does not stop the
    /// inclusion: ``ZWaveJSServerRequest/stopInclusion(entryId:)`` does.
    case addNode(
        entryId: String,
        inclusionStrategy: ZWaveJSInclusionStrategy = .default,
        qrProvisioningInformation: HADashboardValue? = nil,
        qrCodeString: String? = nil,
        plannedProvisioningEntry: HADashboardValue? = nil,
        dsk: String? = nil
    )
    /// `zwave_js/remove_node`: starts an exclusion and follows it.
    case removeNode(entryId: String)
    /// `zwave_js/remove_failed_node`: force-removes a device that no longer answers.
    case removeFailedNode(deviceId: String)
    /// `zwave_js/subscribe_new_devices`: the devices the registry gains while it is open.
    case newDevices(entryId: String)
    /// `zwave_js/subscribe_node_status`: a node waking, sleeping, dying, becoming ready.
    case nodeStatus(deviceId: String)
    /// `zwave_js/subscribe_config_parameter_updates`.
    case configParameterUpdates(deviceId: String)
    /// `zwave_js/refresh_node_info`: starts a re-interview of the device and follows its stages.
    case refreshNodeInfo(deviceId: String)
    /// `zwave_js/subscribe_rebuild_routes_progress`.
    case rebuildRoutesProgress(entryId: String)
    /// `zwave_js/subscribe_controller_statistics`.
    case controllerStatistics(entryId: String)
    /// `zwave_js/subscribe_node_statistics`.
    case nodeStatistics(deviceId: String)
    /// `zwave_js/subscribe_s2_inclusion`: a SmartStart device asking for its key to be verified.
    case s2Inclusion(entryId: String)
    /// `zwave_js/subscribe_firmware_update_status`.
    case firmwareUpdateStatus(deviceId: String)
    /// `zwave_js/backup_nvm`: reads the adapter's memory and hands it over, base64, when done.
    case backupNVM(entryId: String)
    /// `zwave_js/restore_nvm`: writes a backup (base64) over the adapter's memory.
    case restoreNVM(entryId: String, data: String)
    /// `zwave_js/subscribe_log_updates`: the driver's log, and changes of its configuration.
    case logUpdates(entryId: String)

    public var message: IntegrationServerMessage {
        .command(type: "zwave_js/\(command)", data: ZWaveJSServerRequest.object(fields))
    }

    private var command: String {
        switch self {
        case .addNode: "add_node"
        case .removeNode: "remove_node"
        case .removeFailedNode: "remove_failed_node"
        case .newDevices: "subscribe_new_devices"
        case .nodeStatus: "subscribe_node_status"
        case .configParameterUpdates: "subscribe_config_parameter_updates"
        case .refreshNodeInfo: "refresh_node_info"
        case .rebuildRoutesProgress: "subscribe_rebuild_routes_progress"
        case .controllerStatistics: "subscribe_controller_statistics"
        case .nodeStatistics: "subscribe_node_statistics"
        case .s2Inclusion: "subscribe_s2_inclusion"
        case .firmwareUpdateStatus: "subscribe_firmware_update_status"
        case .backupNVM: "backup_nvm"
        case .restoreNVM: "restore_nvm"
        case .logUpdates: "subscribe_log_updates"
        }
    }

    private var fields: [(String, HADashboardValue?)] {
        switch self {
        case let .addNode(entryId, inclusionStrategy, information, qrCodeString, planned, dsk):
            [
                ("entry_id", .string(entryId)),
                ("inclusion_strategy", .number(Double(inclusionStrategy.rawValue))),
                ("qr_code_string", qrCodeString.map(HADashboardValue.string)),
                ("qr_provisioning_information", information),
                ("planned_provisioning_entry", planned),
                ("dsk", dsk.map(HADashboardValue.string)),
            ]
        case let .removeNode(entryId), let .newDevices(entryId), let .rebuildRoutesProgress(entryId),
             let .controllerStatistics(entryId), let .s2Inclusion(entryId), let .backupNVM(entryId),
             let .logUpdates(entryId):
            [("entry_id", .string(entryId))]
        case let .removeFailedNode(deviceId), let .nodeStatus(deviceId), let .configParameterUpdates(deviceId),
             let .refreshNodeInfo(deviceId), let .nodeStatistics(deviceId), let .firmwareUpdateStatus(deviceId):
            [("device_id", .string(deviceId))]
        case let .restoreNVM(entryId, data):
            [("entry_id", .string(entryId)), ("data", .string(data))]
        }
    }

    public var changesServer: Bool {
        switch self {
        case .addNode, .removeNode, .removeFailedNode, .refreshNodeInfo, .restoreNVM:
            true
        // The backup only reads, but the adapter does nothing else while it is read.
        case .backupNVM:
            true
        case .newDevices, .nodeStatus, .configParameterUpdates, .rebuildRoutesProgress, .controllerStatistics,
             .nodeStatistics, .s2Inclusion, .firmwareUpdateStatus, .logUpdates:
            false
        }
    }

    public var isDestructive: Bool {
        switch self {
        // A device excluded or force-removed is gone from the network; a restore replaces the
        // adapter's whole memory.
        case .removeNode, .removeFailedNode, .restoreNVM:
            true
        default:
            false
        }
    }
}
