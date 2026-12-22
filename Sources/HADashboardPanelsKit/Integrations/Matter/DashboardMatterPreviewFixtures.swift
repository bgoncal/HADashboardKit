import Foundation
import HADashboardUIKit

/// The Matter network of the preview server, shaped as the frontend's types
/// (`src/data/matter.ts`).
@MainActor
public enum DashboardMatterPreviewFixtures {
    /// `matter/network_topology`: a border router, a Wi-Fi access point, and four nodes of which
    /// one does not answer.
    public static let topology: HADashboardValue = [
        "collected_at": 1_797_940_800,
        "nodes": [
            [
                "id": "br-1", "kind": "border_router", "network_type": "thread", "host_name": "HomePod-Living-Room",
                "vendor_name": "Apple", "model_name": "HomePod mini", "network_name": "MyHome",
            ],
            ["id": "ap-1", "kind": "wifi_ap", "network_type": "wifi", "ssid": "Home Wi-Fi"],
            [
                "id": "node-1", "kind": "node", "network_type": "thread", "node_id": 12, "ha_device_id": "matter-1",
                "role": "router", "available": true, "network_name": "MyHome",
            ],
            [
                "id": "node-2", "kind": "node", "network_type": "thread", "node_id": 14, "ha_device_id": "matter-2",
                "role": "sleepy_end_device", "available": true, "network_name": "MyHome",
            ],
            [
                "id": "node-3", "kind": "node", "network_type": "wifi", "node_id": 18, "ha_device_id": "matter-3",
                "available": false, "network_name": "Home Wi-Fi",
            ],
            [
                "id": "node-4", "kind": "node", "network_type": "ethernet", "node_id": 21, "ha_device_id": "matter-4",
                "is_bridge": true, "available": true,
            ],
        ],
        "connections": [],
    ]

    /// `matter/node_diagnostics`.
    public static let diagnostics: HADashboardValue = [
        "node_id": 12, "network_type": "thread", "node_type": "routing_end_device", "network_name": "MyHome",
        "ip_adresses": ["fd12:3456:789a:1::c8", "fe80::1c2b:3aff:fe4d:5e6f"], "mac_address": "1e:2b:3a:4d:5e:6f",
        "available": true, "active_fabric_index": 1,
        "active_fabrics": [
            ["fabric_id": 1, "vendor_id": 4939, "fabric_index": 1, "fabric_label": "Home Assistant", "vendor_name": "Nabu Casa"],
            ["fabric_id": 2, "vendor_id": 4937, "fabric_index": 2, "fabric_label": "", "vendor_name": "Apple Home"],
            ["fabric_id": 3, "vendor_id": 24582, "fabric_index": 3, "fabric_label": "Google", "vendor_name": .null],
        ],
    ]

    /// `matter/ping_node`: which of the node's addresses answered.
    public static let ping: HADashboardValue = ["fd12:3456:789a:1::c8": true, "fe80::1c2b:3aff:fe4d:5e6f": false]

    /// `matter/open_commissioning_window`.
    public static let commissioning: HADashboardValue = [
        "setup_pin_code": 20_202_021, "setup_manual_code": "34970112332", "setup_qr_code": "MT:Y.K9042C00KA0648G00",
        "discriminator": 3840, "vendor_id": 4939, "product_id": 32768,
    ]
}
