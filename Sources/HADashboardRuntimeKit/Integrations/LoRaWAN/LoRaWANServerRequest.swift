import Foundation

/// What the LoRaWAN panel reads from the server besides what it follows
/// (``LoRaWANServerSubscription``): what the devices' icons are found by.
public enum LoRaWANServerRequest: IntegrationPanelRequest {
    /// `config/device_registry/list`: the main entry of the devices that are set up.
    case registryDevices
    /// `config_entries/get` with no filter: the integration of each entry.
    case configEntries

    public var message: IntegrationServerMessage {
        switch self {
        case .registryDevices: .command(type: "config/device_registry/list", data: [:])
        case .configEntries: .command(type: "config_entries/get", data: [:])
        }
    }

    public var changesServer: Bool {
        false
    }

    public var isDestructive: Bool {
        false
    }
}
