import Foundation

/// An entity of a Zigbee device, as the device list carries it (`ZHAEntityReference`).
public struct ZHAEntityReference: Equatable, Sendable {
    public var entityId: String?
    public var name: String?
    public var originalName: String?

    public init(entityId: String? = nil, name: String? = nil, originalName: String? = nil) {
        self.entityId = entityId
        self.name = name
        self.originalName = originalName
    }

    public init(value: HADashboardValue) {
        self.init(
            entityId: value["entity_id"]?.stringValue,
            name: value["name"]?.stringValue,
            originalName: value["original_name"]?.stringValue
        )
    }

    /// `computeZHAEntityName`: an empty name stands for the device's own.
    public func displayName(deviceName: String) -> String {
        if name == "" {
            return deviceName
        }
        return name ?? originalName ?? deviceName
    }
}
