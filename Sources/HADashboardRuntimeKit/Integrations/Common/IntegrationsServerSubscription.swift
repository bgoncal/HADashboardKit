import Foundation

/// What the integrations' panels follow on the server: each protocol's own subscriptions, under
/// its name.
public enum IntegrationsServerSubscription: IntegrationPanelSubscription {
    case zha(ZHAServerSubscription)
    case zwaveJS(ZWaveJSServerSubscription)
    case matter(MatterServerSubscription)
    case thread(ThreadServerSubscription)
    case bluetooth(BluetoothServerSubscription)
    case mqtt(MQTTServerSubscription)
    case lorawan(LoRaWANServerSubscription)

    public var message: IntegrationServerMessage {
        switch self {
        case let .zha(subscription): subscription.message
        case let .zwaveJS(subscription): subscription.message
        case let .matter(subscription): subscription.message
        case let .thread(subscription): subscription.message
        case let .bluetooth(subscription): subscription.message
        case let .mqtt(subscription): subscription.message
        case let .lorawan(subscription): subscription.message
        }
    }

    public var changesServer: Bool {
        switch self {
        case let .zha(subscription): subscription.changesServer
        case let .zwaveJS(subscription): subscription.changesServer
        case let .matter(subscription): subscription.changesServer
        case let .thread(subscription): subscription.changesServer
        case let .bluetooth(subscription): subscription.changesServer
        case let .mqtt(subscription): subscription.changesServer
        case let .lorawan(subscription): subscription.changesServer
        }
    }

    public var isDestructive: Bool {
        switch self {
        case let .zha(subscription): subscription.isDestructive
        case let .zwaveJS(subscription): subscription.isDestructive
        case let .matter(subscription): subscription.isDestructive
        case let .thread(subscription): subscription.isDestructive
        case let .bluetooth(subscription): subscription.isDestructive
        case let .mqtt(subscription): subscription.isDestructive
        case let .lorawan(subscription): subscription.isDestructive
        }
    }
}
