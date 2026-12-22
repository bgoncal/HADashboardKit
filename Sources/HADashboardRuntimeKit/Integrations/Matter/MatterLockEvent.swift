import Foundation

/// Something a Matter lock did, and when (`ha-device-info-matter-lock`'s `LockEvent`).
public struct MatterLockEvent: Equatable, Sendable {
    public var type: MatterLockEventType
    public var date: Date

    public init(type: MatterLockEventType, date: Date) {
        self.type = type
        self.date = date
    }

    /// How many events the page lists.
    public static let limit = 10

    /// The lock's recent events, the latest first: the state the lock is in since it last
    /// changed, and what each of the device's event entities last said, when it is an event the
    /// page lists. None while the lock has no state.
    ///
    /// - Parameters:
    ///   - lock: the lock entity's state and when it last changed; `nil` while it has none.
    ///   - events: each event entity's `event_type` and when it last changed.
    public static func recent(
        lock: (state: String, changed: Date)?,
        events: [(type: String?, changed: Date)]
    ) -> [MatterLockEvent] {
        guard let lock else {
            return []
        }
        var recent = [MatterLockEvent(type: MatterLockEventType(lockState: lock.state), date: lock.changed)]
        recent += events.map { MatterLockEvent(type: MatterLockEventType(name: $0.type), date: $0.changed) }
        return Array(
            recent.filter { $0.type != .unknown }
                .sorted { $0.date > $1.date }
                .prefix(limit)
        )
    }

    /// The lock entity of a device and its event entities, among the entities of the registry
    /// given as pairs of an entity's id and its device's: the first lock, and every event entity.
    public static func entityIds(
        ofDevice deviceId: String,
        in entities: [(entityId: String, deviceId: String?)]
    ) -> (lock: String, events: [String])? {
        let own = entities.filter { $0.deviceId == deviceId }.map(\.entityId).sorted()
        guard let lock = own.first(where: { $0.hasPrefix("lock.") }) else {
            return nil
        }
        return (lock, own.filter { $0.hasPrefix("event.") })
    }
}
