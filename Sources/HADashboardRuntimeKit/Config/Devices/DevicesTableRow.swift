import Foundation

/// A device as the devices table lists it (`ha-config-devices-dashboard`'s rows): its names, and
/// what the columns say of it.
public struct DevicesTableRow: Identifiable, Equatable, Sendable {
    public var id: String {
        device.id
    }

    public let device: ConfigDevice
    public let name: String
    public let areaName: String?
    public let floorName: String?
    /// The integrations that provide it, by name, the main one first.
    public let integrationNames: [String]
    /// Their domains, in the same order.
    public let domains: [String]
    public let parentDeviceName: String?
    public let viaDeviceName: String?
    /// The entity whose state is the device's battery level.
    public let batteryEntityId: String?

    public init(
        device: ConfigDevice,
        name: String,
        areaName: String? = nil,
        floorName: String? = nil,
        integrationNames: [String] = [],
        domains: [String] = [],
        parentDeviceName: String? = nil,
        viaDeviceName: String? = nil,
        batteryEntityId: String? = nil
    ) {
        self.device = device
        self.name = name
        self.areaName = areaName
        self.floorName = floorName
        self.integrationNames = integrationNames
        self.domains = domains
        self.parentDeviceName = parentDeviceName
        self.viaDeviceName = viaDeviceName
        self.batteryEntityId = batteryEntityId
    }

    /// The first of its integrations, whose icon the row shows.
    public var domain: String? {
        domains.first
    }

    /// Whether a search finds it: by any of the columns the table filters on.
    public func matches(_ query: String) -> Bool {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else {
            return true
        }
        return [
            name, areaName, floorName, device.manufacturer, device.model, device.modelId, device.swVersion,
            device.serialNumber, parentDeviceName, viaDeviceName,
        ]
        .compactMap { $0 }
        .appending(contentsOf: integrationNames)
        .contains { $0.localizedStandardContains(query) }
    }
}

private extension Array {
    func appending(contentsOf other: [Element]) -> [Element] {
        self + other
    }
}
