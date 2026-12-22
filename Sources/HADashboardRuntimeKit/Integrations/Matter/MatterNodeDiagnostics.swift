import Foundation

/// What a Matter device's node says of itself, from `matter/node_diagnostics`
/// (`MatterNodeDiagnostics`).
public struct MatterNodeDiagnostics: Equatable, Sendable {
    public var nodeId: Double
    public var networkType: MatterNetworkType
    public var nodeType: MatterNodeType
    public var networkName: String?
    /// The server's field is spelled `ip_adresses`.
    public var ipAddresses: [String]
    public var macAddress: String?
    public var isAvailable: Bool
    public var activeFabrics: [MatterFabric]
    /// The index of the fabric that is this server's own, which cannot be removed from here.
    public var activeFabricIndex: Int?

    public init(
        nodeId: Double,
        networkType: MatterNetworkType = .unknown,
        nodeType: MatterNodeType = .unknown,
        networkName: String? = nil,
        ipAddresses: [String] = [],
        macAddress: String? = nil,
        isAvailable: Bool = false,
        activeFabrics: [MatterFabric] = [],
        activeFabricIndex: Int? = nil
    ) {
        self.nodeId = nodeId
        self.networkType = networkType
        self.nodeType = nodeType
        self.networkName = networkName
        self.ipAddresses = ipAddresses
        self.macAddress = macAddress
        self.isAvailable = isAvailable
        self.activeFabrics = activeFabrics
        self.activeFabricIndex = activeFabricIndex
    }

    public init(value: HADashboardValue) {
        self.init(
            nodeId: value["node_id"]?.doubleValue ?? 0,
            networkType: MatterNetworkType(name: value["network_type"]?.stringValue),
            nodeType: MatterNodeType(name: value["node_type"]?.stringValue),
            networkName: value["network_name"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 },
            ipAddresses: value["ip_adresses"]?.stringArrayValue ?? [],
            macAddress: value["mac_address"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 },
            isAvailable: value["available"]?.boolValue ?? false,
            activeFabrics: (value["active_fabrics"]?.arrayValue ?? []).compactMap(MatterFabric.init(value:)),
            activeFabricIndex: value["active_fabric_index"]?.intValue
        )
    }

    /// The node's id as it is written: a whole number, however large.
    public var nodeIdText: String {
        nodeId.rounded() == nodeId ? String(format: "%.0f", nodeId) : String(nodeId)
    }

    /// Whether a fabric can be removed from here: the device answers, and the fabric is not this
    /// server's own.
    public func canRemove(_ fabric: MatterFabric) -> Bool {
        isAvailable && fabric.fabricIndex != activeFabricIndex
    }
}
