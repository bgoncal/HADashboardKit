import Foundation

/// The network's map (`buildLoRaWANTopology`): each connection with its gateways, and each device
/// under the gateways that heard its last uplink, or under its connection when none is known to
/// have.
public struct LoRaWANTopology: Equatable, Sendable {
    public private(set) var nodes: [LoRaWANTopologyNode] = []
    public private(set) var links: [LoRaWANTopologyLink] = []

    public init(_ network: LoRaWANNetwork) {
        nodes = network.connections.map { LoRaWANTopologyNode(kind: .connection, connection: $0) }
        var gateways: Set<String> = []
        for device in network.devices {
            let root = LoRaWANTopologyNode(kind: .connection, connection: device.connection)
            let node = LoRaWANTopologyNode(kind: .device(device), connection: device.connection)
            nodes.append(node)
            let receptions = device.receptions.filter { !$0.gatewayId.isEmpty }
            for reception in receptions {
                let gateway = LoRaWANTopologyNode(
                    kind: .gateway(id: reception.gatewayId),
                    connection: device.connection
                )
                if gateways.insert(gateway.id).inserted {
                    nodes.append(gateway)
                    links.append(LoRaWANTopologyLink(source: root.id, target: gateway.id, kind: .membership))
                }
                links.append(LoRaWANTopologyLink(
                    source: gateway.id,
                    target: node.id,
                    kind: .reception,
                    reception: reception
                ))
            }
            if receptions.isEmpty {
                links.append(LoRaWANTopologyLink(source: root.id, target: node.id, kind: .unobserved))
            }
        }
    }

    /// The map's branches, connection by connection: the connection with the devices no gateway is
    /// known to have heard, then its gateways with those each heard.
    ///
    /// - Parameter search: what is looked for among the connections, gateways and devices.
    public func branches(matching search: String = "") -> [LoRaWANTopologyBranch] {
        nodes.filter { $0.kind == .connection }.flatMap { connection in
            [connection] + children(of: connection, by: .membership).map(\.node)
        }.map { node in
            let kind: LoRaWANTopologyLinkKind = node.kind == .connection ? .unobserved : .reception
            return LoRaWANTopologyBranch(node: node, leaves: children(of: node, by: kind).compactMap { child in
                guard case let .device(device) = child.node.kind else {
                    return nil
                }
                return LoRaWANTopologyBranch.Leaf(device: device, reception: child.link.reception)
            })
        }.compactMap { $0.matching(search) }
    }

    private func children(
        of node: LoRaWANTopologyNode,
        by kind: LoRaWANTopologyLinkKind
    ) -> [(node: LoRaWANTopologyNode, link: LoRaWANTopologyLink)] {
        links.filter { $0.source == node.id && $0.kind == kind }.compactMap { link in
            nodes.first { $0.id == link.target }.map { ($0, link) }
        }
    }
}
