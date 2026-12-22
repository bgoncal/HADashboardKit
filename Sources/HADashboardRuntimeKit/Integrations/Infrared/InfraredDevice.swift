import Foundation

/// An infrared device (`InfraredDevice`, `src/data/infrared.ts`): the entities of the `infrared`
/// domain that are emitters or receivers, grouped by the device they belong to. The server has no
/// command for these: they are read from the entity registry and the states.
public struct InfraredDevice: Equatable, Sendable, Identifiable {
    /// The device's id in the registry, or the entity's id for an entity without a device.
    public var id: String
    public var deviceId: String?
    public var name: String
    public var type: InfraredDeviceType
    /// Whether any of its entities is available.
    public var isOnline: Bool
    /// When it was last used: the most recent of its entities' states, which hold a timestamp.
    public var lastUsed: Date?
    public var entityIds: [String]

    public init(
        id: String,
        deviceId: String? = nil,
        name: String,
        type: InfraredDeviceType,
        isOnline: Bool = true,
        lastUsed: Date? = nil,
        entityIds: [String] = []
    ) {
        self.id = id
        self.deviceId = deviceId
        self.name = name
        self.type = type
        self.isOnline = isOnline
        self.lastUsed = lastUsed
        self.entityIds = entityIds
    }

    /// `computeInfraredDevices`: the proxies of the `infrared` domain grouped by device, in the
    /// order they come. A device with an emitter and a receiver is both; it is online when any of
    /// its entities is; it was last used when the most recent of them was.
    ///
    /// - Parameter deviceName: the name of a device of the registry, when it has one.
    public static func devices(from proxies: [InfraredProxy], deviceName: (String) -> String?) -> [InfraredDevice] {
        var order: [String] = []
        var groups: [String: [InfraredProxy]] = [:]
        for proxy in proxies where proxy.entityId.hasPrefix("infrared.") {
            guard proxy.deviceClass == "emitter" || proxy.deviceClass == "receiver", proxy.state != nil else {
                continue
            }
            let key = proxy.deviceId ?? "entity:\(proxy.entityId)"
            if groups[key] == nil {
                order.append(key)
            }
            groups[key, default: []].append(proxy)
        }
        return order.compactMap { key in
            guard let group = groups[key], let first = group.first else {
                return nil
            }
            let hasEmitter = group.contains { $0.deviceClass == "emitter" }
            let hasReceiver = group.contains { $0.deviceClass == "receiver" }
            return InfraredDevice(
                id: first.deviceId ?? first.entityId,
                deviceId: first.deviceId,
                name: first.deviceId.flatMap(deviceName).flatMap { $0.isEmpty ? nil : $0 } ?? first.name,
                type: hasEmitter && hasReceiver ? .both : (hasEmitter ? .emitter : .receiver),
                isOnline: group.contains { $0.state != "unavailable" },
                lastUsed: group.compactMap { lastUsed($0.state) }.max(),
                entityIds: group.map(\.entityId)
            )
        }
    }

    /// The timestamp a state holds; `nil` for `unknown`, `unavailable`, or anything that is none.
    public static func lastUsed(_ state: String?) -> Date? {
        guard let state, state != "unavailable", state != "unknown" else {
            return nil
        }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: state) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: state)
    }

    /// The dashboard's status: offline with no device, online when every device is, a warning
    /// otherwise.
    public static func status(of devices: [InfraredDevice]) -> InfraredStatus {
        if devices.isEmpty {
            return .offline
        }
        return devices.allSatisfy(\.isOnline) ? .online : .warning
    }
}
