import Foundation

/// What the Bluetooth panel reads from the server or asks it to do, one case per call, with the
/// fields the frontend sends. Most of what the panel shows comes over its subscriptions
/// (``BluetoothServerSubscription``).
public enum BluetoothServerRequest: IntegrationPanelRequest {
    /// `config/device_registry/list`: the device registry, which the frontend's pages take from
    /// their context to find the adapters and to name scanners and devices by.
    case devices
    /// `config_entries/get`: the `bluetooth` entries as the dashboard asks for them
    /// (`getConfigEntries(api, { domain: "bluetooth" })`), or with no domain every config entry,
    /// among which the adapters' page finds the integration behind a proxy (`getConfigEntries(api)`).
    case configEntries(domain: String?)
    /// Enables an adapter's config entry again (`enableConfigEntry`: `config_entries/disable` with
    /// `disabled_by` null). The answer says whether a restart is needed (`require_restart`).
    case enableConfigEntry(entryId: String)

    public var message: IntegrationServerMessage {
        switch self {
        case .devices:
            .command(type: "config/device_registry/list", data: [:])
        case let .configEntries(domain):
            .command(type: "config_entries/get", data: domain.map { ["domain": .string($0)] } ?? [:])
        case let .enableConfigEntry(entryId):
            // Built as a dictionary: a literal of the value's own would leave the null out.
            .command(
                type: "config_entries/disable",
                data: .object(["entry_id": .string(entryId), "disabled_by": .null])
            )
        }
    }

    public var changesServer: Bool {
        switch self {
        case .devices, .configEntries: false
        case .enableConfigEntry: true
        }
    }

    public var isDestructive: Bool {
        false
    }
}
