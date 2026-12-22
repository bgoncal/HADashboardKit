import Foundation

/// A subscription an integration's panel opens: a command the server answers with messages until
/// it is closed. Each protocol has an enum of its own that conforms, one case per subscription.
///
/// Some subscriptions do something for as long as they are open, or start something when they are
/// opened (letting devices join a Zigbee network, including a Z-Wave device): ``changesServer`` says
/// so.
public protocol IntegrationPanelSubscription: Equatable, Sendable {
    /// What is sent to open it, as the frontend's `subscribeMessage` is given it.
    var message: IntegrationServerMessage { get }
    /// Whether opening it changes anything on the server, its network or its devices.
    var changesServer: Bool { get }
    /// Whether what it starts cannot be taken back, or cuts devices off.
    var isDestructive: Bool { get }
}
