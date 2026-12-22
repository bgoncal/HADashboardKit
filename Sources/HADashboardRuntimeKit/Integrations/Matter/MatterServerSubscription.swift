import Foundation

/// What the Matter panel follows on the server, one case per subscription, with the fields the
/// frontend sends.
public enum MatterServerSubscription: IntegrationPanelSubscription {
    /// `matter/subscribe_network_topology`: the network's topology, each time it is collected
    /// again. Each message is read as a ``MatterNetworkTopology``.
    case networkTopology

    public var message: IntegrationServerMessage {
        switch self {
        case .networkTopology:
            .command(type: "matter/subscribe_network_topology", data: [:])
        }
    }

    public var changesServer: Bool {
        false
    }

    public var isDestructive: Bool {
        false
    }
}
