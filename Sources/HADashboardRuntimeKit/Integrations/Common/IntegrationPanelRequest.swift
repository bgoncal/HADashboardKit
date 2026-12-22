import Foundation

/// A request an integration's panel makes to the server and gets one answer to. Each protocol
/// (Zigbee, Z-Wave, Matter…) has an enum of its own that conforms, one case per call.
public protocol IntegrationPanelRequest: Equatable, Sendable {
    /// What is sent, as the frontend sends it.
    var message: IntegrationServerMessage { get }
    /// Whether the request changes anything on the server, its network or its devices. A request
    /// that only reads does not.
    var changesServer: Bool { get }
    /// Whether what the request does cannot be taken back, or cuts devices off: removing a device,
    /// resetting a controller, moving a network to another channel, restoring a backup. The pages
    /// ask before sending one, as the frontend does.
    var isDestructive: Bool { get }
}
