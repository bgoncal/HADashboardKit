import Foundation

/// One entity of the `infrared` domain, as the registry and its state tell it: what the infrared
/// devices are made of.
public struct InfraredProxy: Equatable, Sendable {
    public var entityId: String
    public var deviceId: String?
    /// The entity's own name, used for one without a device.
    public var name: String
    /// The state's `device_class`: only `emitter` and `receiver` count.
    public var deviceClass: String?
    /// The entity's state: a timestamp once it was used, `unknown` or `unavailable` otherwise;
    /// `nil` for an entity that has no state.
    public var state: String?

    public init(entityId: String, deviceId: String? = nil, name: String, deviceClass: String?, state: String?) {
        self.entityId = entityId
        self.deviceId = deviceId
        self.name = name
        self.deviceClass = deviceClass
        self.state = state
    }
}
