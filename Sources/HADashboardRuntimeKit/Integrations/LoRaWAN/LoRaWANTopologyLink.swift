import Foundation

/// A line of the network's map, between two nodes by their ids.
public struct LoRaWANTopologyLink: Equatable, Sendable {
    public var source: String
    public var target: String
    public var kind: LoRaWANTopologyLinkKind
    /// How the gateway heard the device, on a line between the two.
    public var reception: LoRaWANReception?

    public init(
        source: String,
        target: String,
        kind: LoRaWANTopologyLinkKind,
        reception: LoRaWANReception? = nil
    ) {
        self.source = source
        self.target = target
        self.kind = kind
        self.reception = reception
    }
}
