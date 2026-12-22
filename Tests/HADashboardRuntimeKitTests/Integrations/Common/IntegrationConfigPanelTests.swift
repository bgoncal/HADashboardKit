import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// Where an integration's page and its entries lead (`src/data/integration.ts`).
struct IntegrationConfigPanelTests {
    @Test func theBuiltInPanelsAreTheFrontends() {
        #expect(IntegrationConfigPanel.builtIn == [
            "bluetooth": "config/bluetooth", "dhcp": "config/dhcp", "infrared": "config/infrared",
            "lorawan": "config/lorawan", "matter": "config/matter", "modbus": "config/modbus", "mqtt": "config/mqtt",
            "radio_frequency": "config/radio-frequency", "ssdp": "config/ssdp", "thread": "config/thread",
            "usb": "config/serial", "zeroconf": "config/zeroconf", "zha": "config/zha/dashboard",
            "zwave_js": "config/zwave_js/dashboard",
        ])
    }

    @Test func aPanelRegisteredAtRuntimeComesFirst() {
        #expect(IntegrationConfigPanel.path(forDomain: "knx", registered: "knx") == "knx")
        #expect(IntegrationConfigPanel.path(forDomain: "zha", registered: "") == "config/zha/dashboard")
        #expect(IntegrationConfigPanel.path(forDomain: "hue") == nil)
    }

    @Test func theAddressesAreOnesThePanelsRoutesRead() throws {
        #expect(IntegrationConfigPanel.address(forDomain: "zha") == "/config/zha/dashboard")
        #expect(IntegrationConfigPanel.address(forDomain: "zwave_js", entryId: "01ZW")
            == "/config/zwave_js/dashboard?config_entry=01ZW")
        // Every built-in panel of this slice opens on a page, with or without the entry.
        for domain in ["bluetooth", "infrared", "lorawan", "matter", "modbus", "mqtt", "radio_frequency", "thread",
                       "usb", "zha", "zwave_js"] {
            let address = try #require(IntegrationConfigPanel.address(forDomain: domain))
            #expect(IntegrationsRoute(address: address) != nil, "\(domain)")
            let entry = try #require(IntegrationConfigPanel.address(forDomain: domain, entryId: "01X"))
            #expect(IntegrationsRoute(address: entry) != nil, "\(domain)")
        }
        #expect(IntegrationsRoute(address: "/config/zha/dashboard?config_entry=01X") == .zha(.dashboard))
    }
}
