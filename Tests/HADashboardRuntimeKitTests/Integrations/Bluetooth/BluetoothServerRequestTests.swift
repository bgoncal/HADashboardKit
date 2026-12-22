import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the Bluetooth panel sends the server, field by field, as the frontend sends it
/// (`src/data/bluetooth.ts`, `src/data/config_entries.ts`).
struct BluetoothServerRequestTests {
    @Test func theRegistriesAreRead() {
        #expect(BluetoothServerRequest.devices.message == .command(type: "config/device_registry/list", data: [:]))
        #expect(BluetoothServerRequest.configEntries(domain: "bluetooth").message
            == .command(type: "config_entries/get", data: ["domain": "bluetooth"]))
        #expect(BluetoothServerRequest.configEntries(domain: nil).message
            == .command(type: "config_entries/get", data: [:]))
        #expect(!BluetoothServerRequest.devices.changesServer)
        #expect(!BluetoothServerRequest.configEntries(domain: nil).changesServer)
    }

    @Test func anEntryIsEnabledByDisablingItWithNoReason() {
        let request = BluetoothServerRequest.enableConfigEntry(entryId: "01BT")
        #expect(request.message == .command(
            type: "config_entries/disable",
            data: .object(["entry_id": "01BT", "disabled_by": .null])
        ))
        // The null is sent, not left out.
        #expect(request.message.webSocketMessage?.objectValue?["disabled_by"] == .some(.null))
        #expect(request.changesServer)
        #expect(!request.isDestructive)
    }

    @Test func theSubscriptionsAreSentAsTheFrontendSendsThem() {
        #expect(BluetoothServerSubscription.advertisements.message
            == .command(type: "bluetooth/subscribe_advertisements", data: [:]))
        #expect(BluetoothServerSubscription.scannerDetails.message
            == .command(type: "bluetooth/subscribe_scanner_details", data: [:]))
        #expect(BluetoothServerSubscription.connectionAllocations(configEntryId: nil).message
            == .command(type: "bluetooth/subscribe_connection_allocations", data: [:]))
        #expect(BluetoothServerSubscription.connectionAllocations(configEntryId: "01BT").message
            == .command(type: "bluetooth/subscribe_connection_allocations", data: ["config_entry_id": "01BT"]))
        #expect(BluetoothServerSubscription.scannerState(configEntryId: nil).message
            == .command(type: "bluetooth/subscribe_scanner_state", data: [:]))
        #expect(BluetoothServerSubscription.scannerState(configEntryId: "01BT").message
            == .command(type: "bluetooth/subscribe_scanner_state", data: ["config_entry_id": "01BT"]))
        // An empty id is none, as the frontend's check.
        #expect(BluetoothServerSubscription.scannerState(configEntryId: "").message.data == [:])
    }

    @Test func noSubscriptionChangesAnything() {
        let all: [BluetoothServerSubscription] = [
            .advertisements, .scannerDetails, .connectionAllocations(configEntryId: nil), .scannerState(configEntryId: nil),
        ]
        #expect(all.allSatisfy { !$0.changesServer && !$0.isDestructive })
    }

    @Test func theUmbrellaForwards() {
        let request = IntegrationsServerRequest.bluetooth(.enableConfigEntry(entryId: "a"))
        #expect(request.changesServer)
        #expect(request.message.commandType == "config_entries/disable")
        #expect(IntegrationsServerSubscription.bluetooth(.advertisements).message.commandType
            == "bluetooth/subscribe_advertisements")
    }
}
