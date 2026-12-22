import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The connectivity list: `configSections.connectivity` through `filterNavigationPages`.
struct ConnectivityPageTests {
    @Test func thePagesAreTheFrontendsInItsOrder() {
        #expect(ConnectivityPage.allCases.map(\.rawValue) == [
            "matter", "zha", "zwave_js", "knx", "lorawan", "mqtt", "thread", "bluetooth", "serial", "modbus",
            "infrared", "radio_frequency", "insteon", "tags",
        ])
        #expect(ConnectivityPage.allCases.map(\.path) == [
            "/config/matter", "/config/zha", "/config/zwave_js", "/knx", "/config/lorawan", "/config/mqtt",
            "/config/thread", "/config/bluetooth", "/config/serial", "/config/modbus", "/config/infrared",
            "/config/radio-frequency", "/insteon", "/config/tags",
        ])
    }

    @Test func eachPageNeedsItsIntegration() {
        #expect(ConnectivityPage.allCases.map(\.component) == [
            "matter", "zha", "zwave_js", "knx", "lorawan", "mqtt", "thread", "bluetooth", "usb", "modbus", nil,
            "radio_frequency", "insteon", "tag",
        ])
        #expect(ConnectivityPage.allCases.map(\.iconColorHex) == [
            "#2458B3", "#E74011", "#153163", "#4EAA66", "#009fe3", "#660066", "#ED7744", "#0082FC", "#607D8B",
            "#00897B", "#9C27B0", "#E74011", "#E4002C", "#616161",
        ])
    }

    @Test func onlyAnAdministratorIsListedAnything() {
        let all = Set(ConnectivityPage.allCases.compactMap(\.component))
        #expect(ConnectivityPage.listed(
            components: all,
            entityIds: ["infrared.tv"],
            isAdmin: false,
            hasBluetoothConfigEntries: true
        ).isEmpty)
    }

    @Test func aPageIsListedWhenItsIntegrationIsLoaded() {
        let listed = ConnectivityPage.listed(
            components: ["zha", "mqtt", "usb", "tag"],
            entityIds: [],
            isAdmin: true,
            hasBluetoothConfigEntries: false
        )
        #expect(listed == [.zha, .mqtt, .serial, .tags])
    }

    @Test func bluetoothIsListedByItsConfigEntriesOnly() {
        #expect(ConnectivityPage.listed(
            components: ["bluetooth"],
            entityIds: [],
            isAdmin: true,
            hasBluetoothConfigEntries: false
        ).isEmpty)
        #expect(ConnectivityPage.listed(
            components: [],
            entityIds: [],
            isAdmin: true,
            hasBluetoothConfigEntries: true
        ) == [.bluetooth])
    }

    @Test func infraredAndRadioFrequencyNeedAnEntityOfTheirDomain() {
        #expect(ConnectivityPage.listed(
            components: ["radio_frequency"],
            entityIds: ["light.kitchen"],
            isAdmin: true,
            hasBluetoothConfigEntries: false
        ).isEmpty)
        #expect(ConnectivityPage.listed(
            components: ["radio_frequency"],
            entityIds: ["infrared.tv", "radio_frequency.gate"],
            isAdmin: true,
            hasBluetoothConfigEntries: false
        ) == [.infrared, .radioFrequency])
        // Radio frequency needs its integration as well as an entity.
        #expect(ConnectivityPage.listed(
            components: [],
            entityIds: ["radio_frequency.gate"],
            isAdmin: true,
            hasBluetoothConfigEntries: false
        ).isEmpty)
    }
}
