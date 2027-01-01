import Foundation

/// A part of the network's map as a list draws it: a connection's gateway, or the connection
/// itself, with the devices the map hangs from it.
public struct LoRaWANTopologyBranch: Equatable, Sendable, Identifiable {
    /// A device under the branch, and how the gateway heard it (nothing under a connection, where
    /// no gateway is known to have).
    public struct Leaf: Equatable, Sendable, Identifiable {
        public var device: LoRaWANDevice
        public var reception: LoRaWANReception?

        public init(device: LoRaWANDevice, reception: LoRaWANReception? = nil) {
            self.device = device
            self.reception = reception
        }

        public var id: String {
            device.id
        }
    }

    public var node: LoRaWANTopologyNode
    public var leaves: [Leaf]

    public init(node: LoRaWANTopologyNode, leaves: [Leaf] = []) {
        self.node = node
        self.leaves = leaves
    }

    public var id: String {
        node.id
    }

    /// The branch as a search leaves it: whole when the search is for its connection or gateway,
    /// with the devices that match when it is for one of them, or `nil`.
    func matching(_ search: String) -> LoRaWANTopologyBranch? {
        guard !node.matches(search) else {
            return self
        }
        let found = leaves.filter {
            LoRaWANTopologyNode(kind: .device($0.device), connection: node.connection).matches(search)
        }
        return found.isEmpty ? nil : LoRaWANTopologyBranch(node: node, leaves: found)
    }
}
