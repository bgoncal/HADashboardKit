import Foundation

/// What the Thread panel follows on the server, one case per subscription, with the fields the
/// frontend sends.
public enum ThreadServerSubscription: IntegrationPanelSubscription {
    /// `thread/discover_routers`: the border routers found on the network, as they come and go.
    /// Each message is read by ``ThreadRouterDiscovery``.
    case discoverRouters

    public var message: IntegrationServerMessage {
        switch self {
        case .discoverRouters:
            .command(type: "thread/discover_routers", data: [:])
        }
    }

    public var changesServer: Bool {
        false
    }

    public var isDestructive: Bool {
        false
    }
}
