import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What "Add device" on a protocol's integration page does (`protocolIntegrationPicked`).
struct IntegrationAddDeviceTests {
    private func entry(_ id: String, _ domain: String, isDisabled: Bool = false) -> ConfigEntry {
        ConfigEntry(entryId: id, domain: domain, title: id, isDisabled: isDisabled)
    }

    @Test func anIntegrationThatIsNoProtocolOffersNothing() {
        #expect(IntegrationAddDevice(protocol: .unknown, isLoaded: true, entries: [entry("a", "hue")]) == nil)
    }

    @Test func aProtocolThatIsNotSetUpAsksToBeSetUp() {
        for integration in IntegrationProtocol.offered {
            // Not loaded, whatever its entries.
            let entries = [entry("a", integration.rawValue)]
            #expect(IntegrationAddDevice(protocol: integration, isLoaded: false, entries: entries)
                == .setUp(integration))
            // Loaded, with no entry in use: the user's disabled ones and other integrations' do not count.
            let unused = [entry("a", integration.rawValue, isDisabled: true), entry("b", "hue")]
            #expect(IntegrationAddDevice(protocol: integration, isLoaded: true, entries: unused) == .setUp(integration))
            #expect(IntegrationAddDevice.setUp(integration).address == nil)
        }
    }

    @Test func aProtocolThatIsSetUpOpensWhatAddsADevice() {
        let zwave = [entry("off", "zwave_js", isDisabled: true), entry("01ZW", "zwave_js"), entry("02ZW", "zwave_js")]
        #expect(IntegrationAddDevice(protocol: .zwaveJS, isLoaded: true, entries: zwave) == .zwaveJS(entryId: "01ZW"))
        #expect(IntegrationAddDevice(protocol: .zha, isLoaded: true, entries: [entry("z", "zha")]) == .zha)
        #expect(IntegrationAddDevice(protocol: .matter, isLoaded: true, entries: [entry("m", "matter")]) == .matter)
    }

    @Test func theAddressesAreOnesThePanelsRoutesRead() throws {
        #expect(IntegrationAddDevice.zwaveJS(entryId: "01ZW").address == "/config/zwave_js/add?config_entry=01ZW")
        #expect(IntegrationAddDevice.zha.address == "/config/zha/add")
        #expect(IntegrationAddDevice.matter.address == "/config/matter/add")
        for step in [IntegrationAddDevice.zwaveJS(entryId: "01ZW"), .zha, .matter] {
            let address = try #require(step.address)
            #expect(IntegrationsRoute(address: address) != nil, "\(address)")
        }
    }

    @Test func theQuestionLinksToTheFrontendsDocumentation() {
        #expect(IntegrationAddDevice.documentationPath(for: .zwaveJS) == "/docs/z-wave/controllers")
        #expect(IntegrationAddDevice.documentationPath(for: .zha)
            == "/integrations/zha/#known-working-zigbee-radio-modules")
        #expect(IntegrationAddDevice.documentationPath(for: .matter) == "/integrations/matter")
        #expect(IntegrationAddDevice.documentationPath(for: .unknown) == nil)
    }
}
