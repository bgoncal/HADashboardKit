import Foundation

/// What joins two nodes of the network's map (`LoRaWANTopologyLink.kind`).
public enum LoRaWANTopologyLinkKind: String, CaseIterable, Sendable {
    /// A gateway is one of a connection's.
    case membership
    /// A gateway heard a device's last uplink.
    case reception
    /// No gateway is known to have heard the device, which hangs from its connection.
    case unobserved
}
