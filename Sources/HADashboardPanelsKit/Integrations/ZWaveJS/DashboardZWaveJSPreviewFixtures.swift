import Foundation
import HADashboardUIKit

/// The Z-Wave network of the preview server, shaped as the frontend's types
/// (`src/data/zwave_js.ts`).
@MainActor
public enum DashboardZWaveJSPreviewFixtures {
    /// The entry the fixture network belongs to (``DashboardIntegrationsPreviewServer/configEntries``).
    public static let entryId = "01ZWAVE"

    private static func node(_ id: Int, ready: Bool = true, status: Int = 4, controller: Bool = false) -> HADashboardValue {
        [
            "node_id": .number(Double(id)), "ready": .bool(ready), "status": .number(Double(status)),
            "is_secure": true, "is_routing": true, "zwave_plus_version": 2, "highest_security_class": 1,
            "is_controller_node": .bool(controller), "has_firmware_update_cc": .bool(!controller),
        ]
    }

    /// `zwave_js/network_status`.
    public static func network(state: String = "connected", inclusionState: Int = 0) -> HADashboardValue {
        [
            "client": [
                "state": .string(state), "ws_server_url": "ws://core-zwave-js:3000", "server_version": "3.4.0",
                "driver_version": "15.17.1",
            ],
            "controller": [
                "home_id": 3_873_421_042, "sdk_version": "7.23.1", "type": 1, "own_node_id": 1,
                "is_primary": true, "is_sis_present": true, "was_factory_reset": false, "is_suc": true,
                "node_type": 0, "firmware_version": "7.23", "manufacturer_id": 0, "product_id": 4, "product_type": 4,
                "supported_function_types": [], "suc_node_id": 1, "supports_timers": false,
                "supports_long_range": true, "is_rebuilding_routes": false,
                "inclusion_state": .number(Double(inclusionState)), "rf_region": 0,
                "nodes": [node(1, controller: true), node(5), node(7, status: 1), node(12, status: 3), node(14, ready: false)],
            ],
        ]
    }

    /// `zwave_js/get_provisioning_entries`.
    public static let provisioningEntries: [HADashboardValue] = [
        ["dsk": "12345-54321-11111-22222-33333-44444-55555-66666", "securityClasses": [0, 1], "status": 0],
        [
            "dsk": "65432-11111-22222-33333-44444-55555-66666-77777", "securityClasses": [1], "status": 0,
            "nodeId": 5, "device_id": "zwave-5",
        ],
        ["dsk": "24680-13579-24680-13579-24680-13579-24680-13579", "securityClasses": [2], "status": 1],
    ]

    /// `zwave_js/subscribe_controller_statistics`' message.
    public static let controllerStatistics: HADashboardValue = [
        "event": "statistics updated", "source": "controller", "messages_tx": 15_402, "messages_rx": 21_877,
        "messages_dropped_tx": 0, "messages_dropped_rx": 3, "nak": 0, "can": 12, "timeout_ack": 0,
        "timeout_response": 1, "timeout_callback": 4,
    ]

    /// `zwave_js/get_log_config`.
    public static func logConfig(level: String) -> HADashboardValue {
        ["enabled": true, "level": .string(level), "log_to_file": false, "filename": "", "force_console": false]
    }

    /// `zwave_js/subscribe_log_updates`' messages.
    public static let logMessages: [HADashboardValue] = [
        ["type": "log_config", "log_config": logConfig(level: "info")],
        [
            "type": "log_message",
            "log_message": [
                "message": [
                    "2026-12-22T11:58:04.512Z SERIAL « 0x010a000400050431050312b4",
                    "2026-12-22T11:58:04.515Z DRIVER « [Node 005] [REQ] [ApplicationCommand]",
                ],
                "level": "info", "timestamp": "2026-12-22T11:58:04.512Z",
            ],
        ],
        [
            "type": "log_message",
            "log_message": [
                "message": "2026-12-22T11:58:07.020Z CNTRLR   [Node 007] The node is asleep.",
                "level": "info", "timestamp": "2026-12-22T11:58:07.020Z",
            ],
        ],
    ]

    /// An exclusion that finds a device: the controller listens, then the node is gone.
    public static let removeNodeMessages: [HADashboardValue] = [
        ["event": "exclusion started"],
        ["event": "exclusion stopped"],
        ["event": "node removed", "node": ["node_id": 12], "reason": 0],
    ]

    /// A rebuilding of the network's routes that goes through its nodes and is done.
    public static let rebuildRoutesMessages: [HADashboardValue] = [
        ["event": "rebuild routes progress", "rebuild_routes_status": ["5": "pending", "7": "pending", "12": "pending"]],
        ["event": "rebuild routes progress", "rebuild_routes_status": ["5": "done", "7": "skipped", "12": "pending"]],
        ["event": "rebuild routes done", "rebuild_routes_status": ["5": "done", "7": "skipped", "12": "failed"]],
    ]
}
