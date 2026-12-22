import Foundation

/// What the Z-Wave panel follows on the server, one case per subscription, with the fields the
/// frontend sends.
public enum ZWaveJSServerSubscription: IntegrationPanelSubscription {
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
