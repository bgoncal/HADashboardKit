import Foundation

/// What the Bluetooth panel follows on the server, one case per subscription, with the fields the
/// frontend sends (`src/data/bluetooth.ts`). None of them changes anything.
public enum BluetoothServerSubscription: IntegrationPanelSubscription {
    /// `bluetooth/subscribe_advertisements`: the advertisements heard, as messages that add,
    /// change and remove them (``BluetoothAdvertisements/apply(_:)``).
    case advertisements
    /// `bluetooth/subscribe_scanner_details`: the scanners, as messages that add and remove them
    /// (``BluetoothScanners/apply(_:)``).
    case scannerDetails
    /// `bluetooth/subscribe_connection_allocations`: how many connection slots each scanner has
    /// and which devices hold them, of one config entry's scanner when it is given.
    case connectionAllocations(configEntryId: String?)
    /// `bluetooth/subscribe_scanner_state`: the mode each scanner scans in and the one it was
    /// asked for, of one config entry's scanner when it is given.
    case scannerState(configEntryId: String?)

    public var message: IntegrationServerMessage {
        switch self {
        case .advertisements:
            .command(type: "bluetooth/subscribe_advertisements", data: [:])
        case .scannerDetails:
            .command(type: "bluetooth/subscribe_scanner_details", data: [:])
        case let .connectionAllocations(configEntryId):
            .command(type: "bluetooth/subscribe_connection_allocations", data: Self.data(configEntryId))
        case let .scannerState(configEntryId):
            .command(type: "bluetooth/subscribe_scanner_state", data: Self.data(configEntryId))
        }
    }

    public var changesServer: Bool {
        false
    }

    public var isDestructive: Bool {
        false
    }

    /// `config_entry_id`, only when there is one (an empty one is none, as the frontend's check).
    private static func data(_ configEntryId: String?) -> HADashboardValue {
        guard let configEntryId, !configEntryId.isEmpty else {
            return [:]
        }
        return ["config_entry_id": .string(configEntryId)]
    }
}
