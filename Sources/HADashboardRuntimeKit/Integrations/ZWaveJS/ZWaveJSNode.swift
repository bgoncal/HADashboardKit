import Foundation

/// A node of a Z-Wave network as the network's status and `zwave_js/node_status` describe it
/// (`ZWaveJSNodeStatus`).
public struct ZWaveJSNode: Equatable, Identifiable, Sendable {
    public var nodeId: Int
    /// Whether the node's interview is complete.
    public var isReady: Bool
    public var status: ZWaveJSNodeStatus
    /// Whether the node was included securely; `nil` when the driver does not know.
    public var isSecure: Bool?
    public var isRouting: Bool?
    /// The version of Z-Wave Plus the node has; `nil` for a node without it.
    public var zwavePlusVersion: Int?
    public var highestSecurityClass: ZWaveJSSecurityClass?
    public var isControllerNode: Bool
    public var hasFirmwareUpdateCC: Bool

    public var id: Int { nodeId }

    public init(
        nodeId: Int,
        isReady: Bool = true,
        status: ZWaveJSNodeStatus = .alive,
        isSecure: Bool? = nil,
        isRouting: Bool? = nil,
        zwavePlusVersion: Int? = nil,
        highestSecurityClass: ZWaveJSSecurityClass? = nil,
        isControllerNode: Bool = false,
        hasFirmwareUpdateCC: Bool = false
    ) {
        self.nodeId = nodeId
        self.isReady = isReady
        self.status = status
        self.isSecure = isSecure
        self.isRouting = isRouting
        self.zwavePlusVersion = zwavePlusVersion
        self.highestSecurityClass = highestSecurityClass
        self.isControllerNode = isControllerNode
        self.hasFirmwareUpdateCC = hasFirmwareUpdateCC
    }

    public init?(value: HADashboardValue) {
        guard let nodeId = value["node_id"]?.intValue else {
            return nil
        }
        self.init(
            nodeId: nodeId,
            isReady: value["ready"]?.boolValue ?? false,
            status: ZWaveJSNodeStatus(value: value["status"]),
            isSecure: value["is_secure"]?.boolValue,
            isRouting: value["is_routing"]?.boolValue,
            zwavePlusVersion: value["zwave_plus_version"]?.intValue,
            highestSecurityClass: value["highest_security_class"].map(ZWaveJSSecurityClass.init(value:)),
            isControllerNode: value["is_controller_node"]?.boolValue ?? false,
            hasFirmwareUpdateCC: value["has_firmware_update_cc"]?.boolValue ?? false
        )
    }
}
