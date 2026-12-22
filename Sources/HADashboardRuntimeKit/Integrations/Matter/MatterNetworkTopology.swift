import Foundation

/// The Matter network as last collected, from `matter/network_topology` and its subscription
/// (`MatterNetworkTopology`).
public struct MatterNetworkTopology: Equatable, Sendable {
    /// Seconds since 1970.
    public var collectedAt: Double?
    public var nodes: [MatterTopologyNode]
    public var connections: [MatterTopologyConnection]

    public init(
        collectedAt: Double? = nil,
        nodes: [MatterTopologyNode] = [],
        connections: [MatterTopologyConnection] = []
    ) {
        self.collectedAt = collectedAt
        self.nodes = nodes
        self.connections = connections
    }

    public init(value: HADashboardValue) {
        self.init(
            collectedAt: value["collected_at"]?.doubleValue,
            nodes: (value["nodes"]?.arrayValue ?? []).compactMap(MatterTopologyNode.init(value:)),
            connections: (value["connections"]?.arrayValue ?? []).compactMap(MatterTopologyConnection.init(value:))
        )
    }

    /// How many of a set of devices the topology says do not answer: what the dashboard counts
    /// as offline (`node.ha_device_id && deviceIds.has(...) && node.available === false`).
    public func offlineCount(among deviceIds: Set<String>) -> Int {
        nodes.filter { node in
            node.isAvailable == false && node.deviceId.map(deviceIds.contains) == true
        }.count
    }

    /// The links of a node, with the node at their other end.
    public func neighbours(
        of node: MatterTopologyNode
    ) -> [(connection: MatterTopologyConnection, node: MatterTopologyNode)] {
        connections.compactMap { connection in
            let otherId: String
            if connection.source == node.id {
                otherId = connection.target
            } else if connection.target == node.id {
                otherId = connection.source
            } else {
                return nil
            }
            return nodes.first { $0.id == otherId }.map { (connection, $0) }
        }
    }
}
