import Foundation

/// How far the rebuilding of a network's routes is, as its subscription says: the nodes by how
/// their own rebuilding went (`rebuild_routes_status`, by node id).
public struct ZWaveJSRebuildRoutesProgress: Equatable, Sendable {
    public var nodes: [ZWaveJSRebuildRouteStatus: [Int]]

    public init(nodes: [ZWaveJSRebuildRouteStatus: [Int]] = [:]) {
        self.nodes = nodes
    }

    /// Reads a message's `rebuild_routes_status`; `nil` when the message has none.
    public init?(message: HADashboardValue) {
        guard let statuses = message["rebuild_routes_status"]?.objectValue else {
            return nil
        }
        var nodes: [ZWaveJSRebuildRouteStatus: [Int]] = [:]
        for (nodeId, status) in statuses.sorted(by: { (Int($0.key) ?? 0) < (Int($1.key) ?? 0) }) {
            guard let id = Int(nodeId) else {
                continue
            }
            nodes[ZWaveJSRebuildRouteStatus(name: status.stringValue), default: []].append(id)
        }
        self.init(nodes: nodes)
    }

    public func count(_ status: ZWaveJSRebuildRouteStatus) -> Int {
        nodes[status]?.count ?? 0
    }

    /// How many nodes there are in all.
    public var total: Int {
        nodes.values.reduce(0) { $0 + $1.count }
    }

    /// The share of the nodes that are no longer pending, from 0 to 1; `nil` with no node.
    public var fraction: Double? {
        total == 0 ? nil : Double(total - count(.pending)) / Double(total)
    }
}
