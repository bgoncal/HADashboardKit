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

    @Test func thePagesLinkNeedsTheIntegrationLoaded() {
        #expect(IntegrationConfigPanel.pageAddress(forDomain: "zha", components: ["zha", "hue"])
            == "/config/zha/dashboard")
        #expect(IntegrationConfigPanel.pageAddress(forDomain: "zha", components: ["hue"]) == nil)
        #expect(IntegrationConfigPanel.pageAddress(forDomain: "hue", components: ["hue"]) == nil)
        #expect(IntegrationConfigPanel.pageAddress(forDomain: "knx", components: ["knx"], registered: "knx") == "/knx")
    }

    @Test func thePanelIsCalledAsTheConnectivityListCallsIt() {
        #expect(IntegrationConfigPanel.connectivityPage(forDomain: "zha") == .zha)
        #expect(IntegrationConfigPanel.connectivityPage(forDomain: "zwave_js") == .zwaveJS)
        #expect(IntegrationConfigPanel.connectivityPage(forDomain: "usb") == .serial)
        #expect(IntegrationConfigPanel.connectivityPage(forDomain: "infrared") == .infrared)
        #expect(IntegrationConfigPanel.connectivityPage(forDomain: "radio_frequency") == .radioFrequency)
        // A panel that is not in the list goes by its integration's name.
        #expect(IntegrationConfigPanel.connectivityPage(forDomain: "dhcp") == nil)
        #expect(IntegrationConfigPanel.connectivityPage(forDomain: "hue") == nil)
    }

    @Test func anEntryIsConfiguredInThePanelWhileItHasNothingWrongToSay() {
        func entry(_ state: ConfigEntryState, domain: String = "zwave_js", isDisabled: Bool = false) -> ConfigEntry {
            ConfigEntry(entryId: "01ZW", domain: domain, title: "Z-Wave", state: state, isDisabled: isDisabled)
        }
        let address = "/config/zwave_js/dashboard?config_entry=01ZW"
        for state in [ConfigEntryState.loaded, .failedUnload, .unloadInProgress, .unknown] {
            #expect(IntegrationConfigPanel.entryAddress(for: entry(state)) == address, "\(state)")
        }
        for state in [ConfigEntryState.notLoaded, .setupInProgress, .setupError, .migrationError, .setupRetry] {
            #expect(IntegrationConfigPanel.entryAddress(for: entry(state)) == nil, "\(state)")
        }
        #expect(IntegrationConfigPanel.entryAddress(for: entry(.loaded, isDisabled: true)) == nil)
        #expect(IntegrationConfigPanel.entryAddress(for: entry(.loaded, domain: "hue")) == nil)
    }
}
