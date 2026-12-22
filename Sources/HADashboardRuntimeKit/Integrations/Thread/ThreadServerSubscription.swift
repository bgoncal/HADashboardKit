import Foundation

/// What the Thread panel follows on the server, one case per subscription, with the fields the
/// frontend sends.
public enum ThreadServerSubscription: IntegrationPanelSubscription {
    public var message: IntegrationServerMessage {
        switch self {}
    }

    public var changesServer: Bool {
        switch self {}
    }

    public var isDestructive: Bool {
        switch self {}
    }
}
