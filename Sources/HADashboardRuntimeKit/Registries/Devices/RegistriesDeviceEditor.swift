import Foundation

/// The device's settings dialog (`dialog-device-registry-detail`): its fields, what it starts
/// with, what it sends, and what the device page asks before it sends it.
public enum RegistriesDeviceEditor {
    /// The name the user gives the device, its area, its labels and whether it is enabled, in the
    /// dialog's order. The device's own name is the name's placeholder, and the switch is locked
    /// for a device its integration's entry or its parent device disabled.
    public static func fields(for device: ConfigDevice) -> [HADashboardFormField] {
        [
            HADashboardFormField(
                name: "name_by_user",
                kind: .selector(.text(HADashboardTextSelector(placeholder: device.name)))
            ),
            HADashboardFormField(name: "area_id", kind: .selector(.area(HADashboardPlaceSelector()))),
            HADashboardFormField(name: "labels", kind: .selector(.label(isMultiple: true))),
            HADashboardFormField(name: "enabled", kind: .selector(.boolean), isDisabled: isEnabledLocked(device)),
        ]
    }

    /// Whether the switch cannot be changed: `disabled_by` is `config_entry` or `device`.
    public static func isEnabledLocked(_ device: ConfigDevice) -> Bool {
        device.disabledBy == .configEntry || device.disabledBy == .device
    }

    public static func labels(_ strings: RegistriesStrings, device: ConfigDevice) -> [String: String] {
        [
            "name_by_user": strings.devices.name,
            "area_id": strings.area,
            "labels": strings.labels,
            "enabled": strings.devices.enabledLabel(strings.devices.typeName(device.isService)),
        ]
    }

    /// What the switch says under its name: what disabled the device when it was not the user,
    /// then what disabling does.
    public static func helpers(_ strings: RegistriesStrings, device: ConfigDevice) -> [String: String] {
        var note = strings.devices.enabledDescription
        if let disabledBy = device.disabledBy, disabledBy != .user {
            let cause = strings.devices.enabledCause(
                strings.devices.typeName(device.isService),
                strings.devices.disabledBy(disabledBy)
            )
            note = "\(cause) \(note)"
        }
        return ["enabled": note]
    }

    /// What the form starts with: the device's own values.
    public static func data(of device: ConfigDevice) -> [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [
            "labels": .array(device.labels.map(HADashboardValue.string)),
            "enabled": .bool(device.disabledBy == nil),
        ]
        data["name_by_user"] = device.nameByUser.map(HADashboardValue.string)
        data["area_id"] = device.areaId.map(HADashboardValue.string)
        return data
    }

    /// Whether the form disables a device that the user had not disabled: what the device page
    /// asks about the device's entries for.
    public static func isDisabling(_ data: [String: HADashboardValue], device: ConfigDevice) -> Bool {
        data["enabled"]?.boolValue == false && device.disabledBy == nil
    }

    /// The device's entries the page offers to disable instead of the device when the user
    /// disables it: those no other device belongs to and that are not disabled already.
    public static func entriesToDisableInstead(
        of device: ConfigDevice,
        devices: [ConfigDevice],
        entries: [ConfigEntry]
    ) -> [ConfigEntry] {
        device.configEntries.compactMap { entryId in
            let isShared = devices.contains { $0.id != device.id && $0.configEntries.contains(entryId) }
            guard !isShared, let entry = entries.first(where: { $0.entryId == entryId }), !entry.isDisabled else {
                return nil
            }
            return entry
        }
    }

    /// The device's values as the dialog and the page send them: the name trimmed, `null` for a
    /// name or an area left empty, and `disabled_by` only when the user enables the device or
    /// disables it: something else's disabling is left as it is, and so is the device when one of
    /// its entries was disabled in its place.
    public static func changes(
        _ data: [String: HADashboardValue],
        device: ConfigDevice,
        disabledEntryInstead: Bool = false
    ) -> [String: HADashboardValue] {
        var changes: [String: HADashboardValue] = [
            "name_by_user": RegistriesFormValues.textOrNull(data["name_by_user"]),
            "area_id": RegistriesFormValues.textOrNull(data["area_id"]),
            "labels": RegistriesFormValues.list(data["labels"]),
        ]
        let isEnabled = data["enabled"]?.boolValue ?? (device.disabledBy == nil)
        if isEnabled {
            changes["disabled_by"] = .null
        } else if device.disabledBy == nil || device.disabledBy == .user, !disabledEntryInstead {
            changes["disabled_by"] = .string(RegistryDisabler.user.rawValue)
        }
        return changes
    }

    public static func request(
        _ data: [String: HADashboardValue],
        device: ConfigDevice,
        disabledEntryInstead: Bool = false
    ) -> RegistriesServerRequest {
        .updateDevice(
            deviceId: device.id,
            changes: changes(data, device: device, disabledEntryInstead: disabledEntryInstead)
        )
    }

    /// Enables a device the user disabled, as the page's own button does.
    public static func enableRequest(deviceId: String) -> RegistriesServerRequest {
        .updateDevice(deviceId: deviceId, changes: ["disabled_by": .null])
    }
}
