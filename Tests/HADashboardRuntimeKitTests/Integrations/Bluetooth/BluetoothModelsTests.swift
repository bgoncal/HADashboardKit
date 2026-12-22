import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the Bluetooth panel keeps of the server's messages, and what it works out of them.
struct BluetoothModelsTests {
    private static func advertisement(_ address: String, name: String = "x", rssi: Int = -60) -> HADashboardValue {
        [
            "address": .string(address), "connectable": true, "manufacturer_data": ["76": "0215"],
            "name": .string(name), "rssi": .number(Double(rssi)), "service_data": ["fe95": "30585b"],
            "service_uuids": ["fe95"], "source": "00:AA", "time": 1_780_000_000.5, "tx_power": .null, "raw": "0201",
        ]
    }

    @Test func theVocabulariesAreTheFrontends() {
        #expect(BluetoothScannerType.allCases.map(\.rawValue) == ["usb", "uart", "remote", "unknown"])
        #expect(BluetoothScannerType(name: "remote") == .remote)
        #expect(BluetoothScannerType(name: "satellite") == .unknown)
        #expect(BluetoothScannerType(name: nil) == .unknown)
        #expect(BluetoothScannerMode.allCases.map(\.rawValue) == ["active", "passive", "auto", "unknown"])
        #expect(BluetoothScannerMode(name: "passive") == .passive)
        #expect(BluetoothScannerMode(name: "burst") == .unknown)
        #expect(BluetoothScannerMode(name: nil) == nil)
        #expect(BluetoothSummary.Status.allCases.map(\.rawValue) == ["online", "warning", "offline"])
    }

    @Test func anAdvertisementIsRead() throws {
        let advertisement = try #require(BluetoothAdvertisement(value: Self.advertisement("A4:C1", name: "Thermo")))
        #expect(advertisement.address == "A4:C1")
        #expect(advertisement.name == "Thermo")
        #expect(advertisement.rssi == -60)
        #expect(advertisement.manufacturerData == ["76": "0215"])
        #expect(advertisement.serviceData == ["fe95": "30585b"])
        #expect(advertisement.serviceUUIDs == ["fe95"])
        #expect(advertisement.source == "00:AA")
        #expect(advertisement.date == Date(timeIntervalSince1970: 1_780_000_000.5))
        #expect(advertisement.txPower == nil)
        #expect(advertisement.raw == "0201")
        #expect(BluetoothAdvertisement(value: ["name": "no address"]) == nil)
    }

    @Test func advertisementsAreAddedChangedAndRemoved() {
        var advertisements = BluetoothAdvertisements()
        advertisements.apply(["add": [Self.advertisement("A"), Self.advertisement("B")]])
        #expect(advertisements.list.map(\.address) == ["A", "B"])
        // An address added again replaces what was known, in place.
        advertisements.apply(["add": [Self.advertisement("A", name: "again")]])
        #expect(advertisements.list.map(\.name) == ["again", "x"])
        // A change to an address that is not known is dropped.
        advertisements.apply(["change": [Self.advertisement("B", rssi: -40), Self.advertisement("C")]])
        #expect(advertisements.list.map(\.address) == ["A", "B"])
        #expect(advertisements["B"]?.rssi == -40)
        advertisements.apply(["remove": [["address": "A"]]])
        #expect(advertisements.list.map(\.address) == ["B"])
    }

    @Test func scannersAreAddedAndRemoved() {
        var scanners = BluetoothScanners()
        scanners.apply(["add": [
            ["source": "00:AA", "connectable": true, "name": "hci0", "adapter": "hci0", "scanner_type": "usb"],
            ["source": "00:BB", "connectable": false, "name": "proxy", "adapter": "proxy"],
        ]])
        #expect(scanners["00:AA"]?.type == .usb)
        #expect(scanners["00:BB"]?.type == .unknown)
        #expect(scanners.sorted.map(\.name) == ["hci0", "proxy"])
        scanners.apply(["remove": [["source": "00:AA"]]])
        #expect(scanners["00:AA"] == nil)
    }

    @Test func aScannerInAnotherModeThanAskedIsAMismatch() throws {
        func state(_ current: HADashboardValue, _ requested: HADashboardValue) throws -> BluetoothScannerState {
            try #require(BluetoothScannerState(value: [
                "source": "00:AA", "adapter": "hci0", "current_mode": current, "requested_mode": requested,
            ]))
        }
        #expect(try !state("active", "active").isMismatch)
        #expect(try state("passive", "active").isMismatch)
        #expect(try state(.null, "active").isMismatch)
        // A scanner left to choose is never one.
        #expect(try !state("passive", "auto").isMismatch)
        #expect(try !state(.null, "auto").isMismatch)
        #expect(try state(.null, "active").currentMode == nil)
    }

    @Test func theSummaryCountsSlotsAndSaysHowTheNetworkIs() throws {
        let allocations = BluetoothAllocation.list(from: [
            ["source": "00:AA", "slots": 5, "free": 3, "allocated": ["A", "B"]],
            ["source": "00:BB", "slots": 3, "free": 3, "allocated": []],
        ])
        #expect(allocations.map(\.used) == [2, 0])
        let mismatch = try #require(BluetoothScannerState(value: [
            "source": "00:BB", "adapter": "p", "current_mode": "passive", "requested_mode": "active",
        ]))
        let online = BluetoothSummary(adapterCount: 2, allocations: allocations, states: [])
        #expect(online.totalSlots == 8)
        #expect(online.usedSlots == 2)
        #expect(online.status == .online)
        #expect(BluetoothSummary(adapterCount: 2, allocations: [], states: [mismatch]).status == .warning)
        #expect(BluetoothSummary(adapterCount: 0, allocations: [], states: [mismatch]).status == .offline)
        // Not counted yet is not offline.
        #expect(BluetoothSummary(adapterCount: nil, allocations: [], states: []).status == .online)
    }

    @Test func theConnectionRowsAreTheAllocatedAddresses() {
        let allocations = BluetoothAllocation.list(from: [
            ["source": "00:BB", "slots": 3, "free": 2, "allocated": ["C"]],
            ["source": "00:AA", "slots": 5, "free": 3, "allocated": ["A", "B"]],
        ])
        let rows = BluetoothConnectionRow.rows(from: Dictionary(uniqueKeysWithValues: allocations.map { ($0.source, $0) }))
        #expect(rows == [
            BluetoothConnectionRow(address: "A", source: "00:AA"),
            BluetoothConnectionRow(address: "B", source: "00:AA"),
            BluetoothConnectionRow(address: "C", source: "00:BB"),
        ])
    }

    @Test func adaptersAreTheDevicesWithABluetoothConnectionOfABluetoothEntry() {
        let devices = ConfigDevice.list(from: [
            ["id": "a", "name": "hci0", "config_entries": ["e1"], "connections": [["bluetooth", "00:AA"]]],
            ["id": "b", "name": "hci1", "config_entries": ["e2"], "connections": [["bluetooth", "00:BB"]]],
            // A Bluetooth device of another integration is no adapter.
            ["id": "c", "name": "Thermo", "config_entries": ["x"], "connections": [["bluetooth", "A4:C1"]]],
            // Nor is a device of a Bluetooth entry without a Bluetooth connection.
            ["id": "d", "name": "Odd", "config_entries": ["e1"], "connections": [["mac", "aa:bb"]]],
        ])
        let entries = ConfigEntry.list(from: [
            ["entry_id": "e1", "domain": "bluetooth", "title": "hci0", "disabled_by": .null],
            ["entry_id": "e2", "domain": "bluetooth", "title": "hci1", "disabled_by": "user"],
            ["entry_id": "e3", "domain": "bluetooth", "title": "gone", "disabled_by": "user"],
            ["entry_id": "e4", "domain": "bluetooth", "title": "ignored", "disabled_by": .null],
        ])
        let adapters = BluetoothAdapters(devices: devices, entries: entries)
        #expect(adapters.enabled.map(\.id) == ["a"])
        #expect(adapters.enabled.first?.address == "00:AA")
        #expect(adapters.disabled.map(\.id) == ["b"])
        // A disabled entry without a device can still be enabled; an enabled one without is no adapter.
        #expect(adapters.disabledEntriesWithoutDevice.map(\.entryId) == ["e3"])
        #expect(BluetoothAdapters.devicesByAddress(devices).keys.sorted() == ["00:AA", "00:BB", "A4:C1"])
    }

    @Test func bytesAreWrittenAsTheDialogWritesThem() {
        #expect(BluetoothHex.bytes("0215fda5") == "0x02 0x15 0xFD 0xA5")
        #expect(BluetoothHex.bytes("abc") == "0xAB")
        #expect(BluetoothHex.bytes("") == "")
    }
}
