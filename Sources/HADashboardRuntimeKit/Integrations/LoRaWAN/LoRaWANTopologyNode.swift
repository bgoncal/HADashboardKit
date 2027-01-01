import Foundation

/// A node of the network's map (`LoRaWANTopologyNode`): a connection, a gateway of one, or a
/// device of one.
public struct LoRaWANTopologyNode: Equatable, Sendable, Identifiable {
    public enum Kind: Equatable, Sendable {
        case connection
        case gateway(id: String)
        case device(LoRaWANDevice)
    }

    public var kind: Kind
    /// The connection the node is, or belongs to.
    public var connection: LoRaWANConnection

    public init(kind: Kind, connection: LoRaWANConnection) {
        self.kind = kind
        self.connection = connection
    }

    public var id: String {
        switch kind {
        case .connection: "connection:\(connection.id)"
        case let .gateway(id): "gateway:\(connection.id):\(id)"
        case let .device(device): "device:\(connection.id):\(device.devEUI)"
        }
    }

    public var name: String {
        switch kind {
        case .connection: connection.title
        case let .gateway(id): id
        case let .device(device): device.name
        }
    }

    /// Whether the map's search keeps the node: by its name, its id or a device's model.
    public func matches(_ search: String) -> Bool {
        let text = search.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else {
            return true
        }
        var words = [name, id]
        if case let .device(device) = kind {
            words.append(device.model ?? "")
        }
        return words.contains { $0.localizedCaseInsensitiveContains(text) }
    }
}
