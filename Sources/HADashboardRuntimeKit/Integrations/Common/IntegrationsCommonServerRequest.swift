import Foundation

/// What several of the integrations' panels read that is no protocol's own.
public enum IntegrationsCommonServerRequest: IntegrationPanelRequest {
    /// `config_entries/get` with a `domain`: the entries of one integration, as the panels ask
    /// for them (`getConfigEntries(hass, { domain })`).
    case configEntries(domain: String)
    /// `config/device_registry/update` with the name the user gives a device and its area, as a
    /// panel sends them once it has added the device (`updateDeviceRegistryEntry`): the area is
    /// left out when none is chosen.
    case updateDevice(deviceId: String, nameByUser: String, areaId: String?)

    public var message: IntegrationServerMessage {
        switch self {
        case let .configEntries(domain):
            return .command(type: "config_entries/get", data: ["domain": .string(domain)])
        case let .updateDevice(deviceId, nameByUser, areaId):
            var data: [String: HADashboardValue] = ["device_id": .string(deviceId), "name_by_user": .string(nameByUser)]
            if let areaId {
                data["area_id"] = .string(areaId)
            }
            return .command(type: "config/device_registry/update", data: .object(data))
        }
    }

    public var changesServer: Bool {
        switch self {
        case .configEntries: false
        case .updateDevice: true
        }
    }

    public var isDestructive: Bool {
        false
    }
}
