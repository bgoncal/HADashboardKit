import Foundation

/// A node of the Matter network's topology (`MatterNetworkTopologyNode`).
public struct MatterTopologyNode: Equatable, Identifiable, Sendable {
    public var id: String
    /// `border_router`, `wifi_ap`, `thread_unknown`, or a Matter node's own kind: a plain word
    /// on the wire, kept as the server writes it.
    public var kind: String
    public var networkType: String
    public var nodeId: Double?
    public var deviceId: String?
    public var role: String?
    public var isAvailable: Bool?
    public var isBridge: Bool?
    public var networkName: String?
    public var ssid: String?
    public var hostName: String?
    public var vendorName: String?
    public var modelName: String?
    /// Seconds since 1970.
    public var lastSeen: Double?

    public init(
        id: String,
        kind: String,
        networkType: String,
        nodeId: Double? = nil,
        deviceId: String? = nil,
        role: String? = nil,
        isAvailable: Bool? = nil,
        isBridge: Bool? = nil,
        networkName: String? = nil,
        ssid: String? = nil,
        hostName: String? = nil,
        vendorName: String? = nil,
        modelName: String? = nil,
        lastSeen: Double? = nil
    ) {
        self.id = id
        self.kind = kind
        self.networkType = networkType
        self.nodeId = nodeId
        self.deviceId = deviceId
        self.role = role
        self.isAvailable = isAvailable
        self.isBridge = isBridge
        self.networkName = networkName
        self.ssid = ssid
        self.hostName = hostName
        self.vendorName = vendorName
        self.modelName = modelName
        self.lastSeen = lastSeen
    }

    public init?(value: HADashboardValue) {
        guard let id = value["id"]?.stringValue else {
            return nil
        }
        self.init(
            id: id,
            kind: value["kind"]?.stringValue ?? "",
            networkType: value["network_type"]?.stringValue ?? "",
            nodeId: value["node_id"]?.doubleValue,
            deviceId: value["ha_device_id"]?.stringValue,
            role: value["role"]?.stringValue,
            isAvailable: value["available"]?.boolValue,
            isBridge: value["is_bridge"]?.boolValue,
            networkName: value["network_name"]?.stringValue,
            ssid: value["ssid"]?.stringValue,
            hostName: value["host_name"]?.stringValue,
            vendorName: value["vendor_name"]?.stringValue,
            modelName: value["model_name"]?.stringValue,
            lastSeen: value["last_seen"]?.doubleValue
        )
    }

    /// The roles that route (`ROUTER_ROLES`).
    private static let routerRoles: Set<String> = ["leader", "router", "reed"]

    /// What the node is drawn as, in the order the frontend decides it.
    public var category: MatterTopologyNodeCategory {
        if kind == "border_router" {
            return .borderRouter
        }
        if kind == "wifi_ap" {
            return .wifiAccessPoint
        }
        if kind == "thread_unknown" {
            return .unknown
        }
        if isAvailable == false {
            return .offline
        }
        if isBridge == true {
            return .bridge
        }
        return role.map(Self.routerRoles.contains) == true ? .router : .endDevice
    }

    /// The name of a node that is no device of the home, when the topology gives one
    /// (`getTopologyNodeName`): a border router's host name or its vendor and model, an access
    /// point's SSID or network name. `nil` where the frontend falls back on its own words.
    public var ownName: String? {
        switch kind {
        case "border_router":
            if let hostName, !hostName.isEmpty {
                return hostName
            }
            let parts = [vendorName, modelName].compactMap { $0 }.filter { !$0.isEmpty }
            return parts.isEmpty ? nil : parts.joined(separator: " ")
        case "wifi_ap":
            return [ssid, networkName].compactMap { $0 }.first { !$0.isEmpty }
        default:
            return nil
        }
    }
}
