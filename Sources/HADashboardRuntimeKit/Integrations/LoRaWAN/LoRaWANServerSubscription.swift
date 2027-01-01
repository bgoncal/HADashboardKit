import Foundation

/// What the LoRaWAN panel follows on the server (`src/data/lorawan.ts`).
public enum LoRaWANServerSubscription: IntegrationPanelSubscription {
    /// `lorawan/devices/subscribe`: the devices and the connections, all of them again whenever
    /// something of theirs changes.
    case devices

    public var message: IntegrationServerMessage {
        switch self {
        case .devices: .command(type: "lorawan/devices/subscribe", data: [:])
        }
    }

    public var changesServer: Bool {
        false
    }

    public var isDestructive: Bool {
        false
    }
}
