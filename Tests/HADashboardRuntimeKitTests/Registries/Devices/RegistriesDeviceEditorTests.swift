import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The device's settings dialog: `dialog-device-registry-detail` and the device page's
/// `_showSettings`.
struct RegistriesDeviceEditorTests {
    private let device = ConfigDevice(
        id: "lamp",
        name: "Hue color lamp 1",
        nameByUser: "Ceiling light",
        areaId: "living_room",
        configEntries: ["hue"],
        labels: ["energy_saving"]
    )

    @Test func theFieldsAreTheDialogsInItsOrder() {
        let fields = RegistriesDeviceEditor.fields(for: device)
        #expect(fields.map(\.name) == ["name_by_user", "area_id", "labels", "enabled"])
        #expect(fields[0].kind == .selector(.text(HADashboardTextSelector(placeholder: "Hue color lamp 1"))))
        #expect(fields[1].kind == .selector(.area(HADashboardPlaceSelector())))
        #expect(fields[2].kind == .selector(.label(isMultiple: true)))
        #expect(fields[3].kind == .selector(.boolean))
        #expect(fields.allSatisfy { !$0.isRequired })
        #expect(!fields[3].isDisabled)
    }

    @Test func theSwitchIsLockedForWhatAnEntryOrAParentDisabled() {
        #expect(RegistriesDeviceEditor.isEnabledLocked(ConfigDevice(id: "a", disabledBy: .configEntry)))
        #expect(RegistriesDeviceEditor.isEnabledLocked(ConfigDevice(id: "a", disabledBy: .device)))
        #expect(!RegistriesDeviceEditor.isEnabledLocked(ConfigDevice(id: "a", disabledBy: .user)))
        #expect(!RegistriesDeviceEditor.isEnabledLocked(ConfigDevice(id: "a", disabledBy: .integration)))
        #expect(RegistriesDeviceEditor.fields(for: ConfigDevice(id: "a", disabledBy: .device))[3].isDisabled)
    }

    @Test func theWordsSayWhatTheDeviceIsAndWhatDisabledIt() {
        let strings = RegistriesStrings()
        #expect(RegistriesDeviceEditor.labels(strings, device: device) == [
            "name_by_user": "Name", "area_id": "Area", "labels": "Labels", "enabled": "Enable device",
        ])
        let service = ConfigDevice(id: "s", isService: true, disabledBy: .configEntry)
        #expect(RegistriesDeviceEditor.labels(strings, device: service)["enabled"] == "Enable service")
        #expect(RegistriesDeviceEditor.helpers(strings, device: device) == [
            "enabled": "Disabled devices and services will not be shown and entities belonging to them will be "
                + "disabled, too.",
        ])
        #expect(RegistriesDeviceEditor.helpers(strings, device: service)["enabled"]?
            .hasPrefix("The service is disabled by Config entry Disabled devices") == true)
        let byUser = ConfigDevice(id: "u", disabledBy: .user)
        #expect(RegistriesDeviceEditor.helpers(strings, device: byUser)["enabled"]?.hasPrefix("Disabled") == true)
    }

    @Test func theFormStartsWithTheDevicesValues() {
        #expect(RegistriesDeviceEditor.data(of: device) == [
            "name_by_user": "Ceiling light",
            "area_id": "living_room",
            "labels": ["energy_saving"],
            "enabled": true,
        ])
        #expect(RegistriesDeviceEditor.data(of: ConfigDevice(id: "a", disabledBy: .integration)) == [
            "labels": [],
            "enabled": false,
        ])
    }

    @Test func theUpdateIsWhatTheDialogSends() {
        let data: [String: HADashboardValue] = [
            "name_by_user": "  Lamp  ", "area_id": "kitchen", "labels": ["a", "b"], "enabled": true,
        ]
        #expect(RegistriesDeviceEditor.request(data, device: device) == .updateDevice(deviceId: "lamp", changes: [
            "name_by_user": "Lamp", "area_id": "kitchen", "labels": ["a", "b"], "disabled_by": .null,
        ]))
        #expect(RegistriesDeviceEditor.request(data, device: device).data == .object([
            "device_id": "lamp", "name_by_user": "Lamp", "area_id": "kitchen", "labels": ["a", "b"],
            "disabled_by": .null,
        ]))
        // `trim() || null`, `areaId || null`.
        let cleared = RegistriesDeviceEditor.changes(["name_by_user": " ", "enabled": true], device: device)
        #expect(cleared == ["name_by_user": .null, "area_id": .null, "labels": [], "disabled_by": .null])
    }

    @Test func disablingIsTheUsersAndSomethingElsesIsLeftAlone() {
        #expect(RegistriesDeviceEditor.changes(["enabled": false], device: device)["disabled_by"] == .string("user"))
        let byUser = ConfigDevice(id: "u", disabledBy: .user)
        #expect(RegistriesDeviceEditor.changes(["enabled": false], device: byUser)["disabled_by"] == .string("user"))
        #expect(RegistriesDeviceEditor.changes(["enabled": true], device: byUser)["disabled_by"] == .null)
        // The page deletes a `disabled_by` that is neither `null` nor `user` before it sends.
        let byIntegration = ConfigDevice(id: "i", disabledBy: .integration)
        #expect(RegistriesDeviceEditor.changes(["enabled": false], device: byIntegration)["disabled_by"] == nil)
        #expect(RegistriesDeviceEditor.changes(["enabled": true], device: byIntegration)["disabled_by"] == .null)
        // An entry was disabled in the device's place: the device itself is left enabled.
        let instead = RegistriesDeviceEditor.changes(["enabled": false], device: device, disabledEntryInstead: true)
        #expect(instead["disabled_by"] == nil)
        #expect(RegistriesDeviceEditor.enableRequest(deviceId: "lamp").data == .object([
            "device_id": "lamp", "disabled_by": .null,
        ]))
    }

    @Test func disablingTheLastDeviceOfAnEntryOffersToDisableTheEntry() {
        let other = ConfigDevice(id: "other", configEntries: ["shared"])
        let lamp = ConfigDevice(id: "lamp", configEntries: ["hue", "shared", "off", "gone"])
        let entries = [
            ConfigEntry(entryId: "hue", domain: "hue", title: "Hue Bridge"),
            ConfigEntry(entryId: "shared", domain: "zha", title: "Zigbee"),
            ConfigEntry(entryId: "off", domain: "shelly", title: "Plug", isDisabled: true),
        ]
        #expect(RegistriesDeviceEditor.entriesToDisableInstead(of: lamp, devices: [lamp, other], entries: entries)
            .map(\.entryId) == ["hue"])
        #expect(RegistriesDeviceEditor.isDisabling(["enabled": false], device: lamp))
        #expect(!RegistriesDeviceEditor.isDisabling(["enabled": true], device: lamp))
        let byUser = ConfigDevice(id: "u", disabledBy: .user)
        #expect(!RegistriesDeviceEditor.isDisabling(["enabled": false], device: byUser))
    }
}
