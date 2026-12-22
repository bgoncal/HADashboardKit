import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// What the device page's menu is decided on: `_getDiagnosticButtons`, `_getDeleteActions`.
struct RegistriesDeviceActionsTests {
    private func details(
        _ id: String,
        domain: String,
        state: ConfigEntryState = .loaded,
        removes: Bool = false
    ) -> RegistriesConfigEntryDetails {
        RegistriesConfigEntryDetails(
            entry: ConfigEntry(entryId: id, domain: domain, title: id, state: state),
            supportsRemoveDevice: removes
        )
    }

    @Test func diagnosticsAreTheDevicesOwnWhenTheIntegrationHasThem() {
        let entries = [
            details("hue", domain: "hue"),
            details("cast", domain: "cast"),
            details("none", domain: "met"),
            details("broken", domain: "zha", state: .setupRetry),
            details("unknown", domain: "shelly"),
        ]
        let handlers = [
            "hue": RegistriesDiagnosticsHandler(domain: "hue", handlesConfigEntry: true, handlesDevice: true),
            "cast": RegistriesDiagnosticsHandler(domain: "cast", handlesConfigEntry: true),
            "met": RegistriesDiagnosticsHandler(domain: "met"),
            "zha": RegistriesDiagnosticsHandler(domain: "zha", handlesConfigEntry: true, handlesDevice: true),
        ]
        let links = RegistriesDeviceActions.diagnostics(deviceId: "lamp", entries: entries, handlers: handlers)
        #expect(links == [
            RegistriesDeviceDiagnosticsLink(
                entryId: "hue", domain: "hue", path: "/api/diagnostics/config_entry/hue/device/lamp"
            ),
            RegistriesDeviceDiagnosticsLink(
                entryId: "cast", domain: "cast", path: "/api/diagnostics/config_entry/cast"
            ),
        ])
        #expect(RegistriesServerRequest.signPath(path: links[0].path).data == [
            "path": "/api/diagnostics/config_entry/hue/device/lamp",
        ])
        #expect(RegistriesServerRequest.diagnosticsHandler(domain: "hue").data == ["domain": "hue"])
    }

    @Test func aDeviceIsRemovedFromTheLoadedEntriesThatLetGoOfIt() {
        let entries = [
            details("hue", domain: "hue", removes: true),
            details("zha", domain: "zha"),
            details("broken", domain: "shelly", state: .setupError, removes: true),
        ]
        #expect(RegistriesDeviceActions.removals(entries: entries).map(\.id) == ["hue"])
        #expect(RegistriesServerRequest.removeDevice(deviceId: "lamp").command == "config/device_registry/remove")
        #expect(RegistriesServerRequest.removeDevice(deviceId: "lamp").data == ["device_id": "lamp"])
        #expect(RegistriesServerRequest.removeDevice(deviceId: "lamp").isDestructive)
    }

    @Test func theDevicesEntriesAreItsOwnTheMainOneFirst() {
        let device = ConfigDevice(id: "lamp", configEntries: ["zha", "gone", "hue"], primaryConfigEntry: "hue")
        let all = [details("zha", domain: "zha"), details("hue", domain: "hue"), details("met", domain: "met")]
        #expect(RegistriesDeviceActions.entries(of: device, in: all).map(\.id) == ["hue", "zha"])
    }

    @Test func theLinkedDevicesAreReadFromTheServersAnswer() {
        #expect(RegistriesDeviceActions.linkedDeviceIds(from: ["linked_devices": ["a", "b"]]) == ["a", "b"])
        #expect(RegistriesDeviceActions.linkedDeviceIds(from: .null).isEmpty)
        #expect(RegistriesServerRequest.linkedDevices(deviceId: "lamp").command
            == "config/device_registry/list_linked_devices")
    }

    @Test func theWordsAreTheDevicePages() {
        let strings = RegistriesDeviceStrings()
        #expect(strings.downloadDiagnosticsIntegration("Philips Hue") == "Download Philips Hue diagnostics")
        #expect(strings.deleteDeviceIntegration("Philips Hue") == "Remove device from Philips Hue")
        #expect(strings.confirmDeleteIntegration("Philips Hue")
            == "Are you sure you want to remove this device from Philips Hue?")
        #expect(strings.confirmDisableEntryMessage("Hue Bridge")
            == "There are no more devices for the config entry Hue Bridge, do you want to disable the config "
            + "entry instead?")
        #expect(strings.enabledCause("device", "Config entry") == "The device is disabled by Config entry")
        #expect(strings.unnamedDevice(strings.typeName(true)) == "Unnamed service")
        #expect([RegistryDisabler.user, .integration, .configEntry, .device].map(strings.disabledBy) == [
            "User", "Integration", "Config entry", "Device",
        ])
    }
}
