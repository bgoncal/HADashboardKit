import Foundation

/// What the device page decides its menu on (`ha-config-device-page`'s `_getDiagnosticButtons` and
/// `_getDeleteActions`): which of the device's entries hand out diagnostics and which let go of it.
public enum RegistriesDeviceActions {
    /// The downloads of diagnostics, one for each loaded entry of the device whose integration
    /// hands out diagnostics for a device or for an entry: the device's own when it does, else the
    /// entry's.
    ///
    /// - Parameters:
    ///   - entries: The device's entries, the main one first.
    ///   - handlers: What each integration hands out, by its domain (`diagnostics/get`).
    public static func diagnostics(
        deviceId: String,
        entries: [RegistriesConfigEntryDetails],
        handlers: [String: RegistriesDiagnosticsHandler]
    ) -> [RegistriesDeviceDiagnosticsLink] {
        entries.compactMap { details in
            let entry = details.entry
            guard entry.state == .loaded, let handler = handlers[entry.domain],
                  handler.handlesDevice || handler.handlesConfigEntry else {
                return nil
            }
            return RegistriesDeviceDiagnosticsLink(
                entryId: entry.entryId,
                domain: entry.domain,
                path: RegistriesServerRequest.diagnosticsPath(
                    entryId: entry.entryId,
                    deviceId: handler.handlesDevice ? deviceId : nil
                )
            )
        }
    }

    /// The device's entries that let go of it, which the menu offers to remove it from: the loaded
    /// ones whose integration `supports_remove_device`.
    public static func removals(entries: [RegistriesConfigEntryDetails]) -> [RegistriesConfigEntryDetails] {
        entries.filter { $0.entry.state == .loaded && $0.supportsRemoveDevice }
    }

    /// The device's entries among all of them, the main one first (`_integrations`).
    public static func entries(
        of device: ConfigDevice,
        in entries: [RegistriesConfigEntryDetails]
    ) -> [RegistriesConfigEntryDetails] {
        device.orderedConfigEntries.compactMap { entryId in entries.first { $0.entry.entryId == entryId } }
    }

    /// The ids of the devices that share hardware with a device, from the reply to
    /// `config/device_registry/list_linked_devices`.
    public static func linkedDeviceIds(from answer: HADashboardValue) -> [String] {
        answer["linked_devices"]?.stringArrayValue ?? []
    }
}
