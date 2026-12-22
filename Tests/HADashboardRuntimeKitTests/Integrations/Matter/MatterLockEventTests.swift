import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// A Matter lock's recent events on its device's page (`ha-device-info-matter-lock`).
struct MatterLockEventTests {
    private func date(_ seconds: TimeInterval) -> Date {
        Date(timeIntervalSince1970: seconds)
    }

    @Test func theEventTypesAreTheFrontends() {
        #expect(MatterLockEventType.allCases.map(\.rawValue)
            == ["lock", "unlock", "lock_jammed", "lock_failure", "invalid_pin", "unknown"])
        #expect(MatterLockEventType(name: "invalid_pin") == .invalidPin)
        #expect(MatterLockEventType(name: "door_open") == .unknown)
        #expect(MatterLockEventType(name: nil) == .unknown)
        #expect(MatterLockEventType(lockState: "locked") == .lock)
        #expect(MatterLockEventType(lockState: "unlocked") == .unlock)
        #expect(MatterLockEventType(lockState: "jammed") == .lockJammed)
        #expect(MatterLockEventType(lockState: "unlocking") == .unknown)
        #expect(MatterLockEventType(lockState: nil) == .unknown)
    }

    @Test func theLocksStateAndItsEventEntitiesAreListedLatestFirst() {
        let events = MatterLockEvent.recent(
            lock: ("locked", date(300)),
            events: [("unlock", date(100)), ("invalid_pin", date(400)), ("door_open", date(500)), (nil, date(600))]
        )
        #expect(events == [
            MatterLockEvent(type: .invalidPin, date: date(400)), MatterLockEvent(type: .lock, date: date(300)),
            MatterLockEvent(type: .unlock, date: date(100)),
        ])
    }

    @Test func aLockWithoutAStateHasNoEventsAndAStateThatIsNoEventIsLeftOut() {
        #expect(MatterLockEvent.recent(lock: nil, events: [("unlock", date(100))]).isEmpty)
        #expect(MatterLockEvent.recent(lock: ("unlocking", date(300)), events: [("unlock", date(100))])
            == [MatterLockEvent(type: .unlock, date: date(100))])
        #expect(MatterLockEvent.recent(lock: ("unavailable", date(300)), events: []).isEmpty)
    }

    @Test func noMoreThanTenAreListed() {
        let many = (0 ..< 15).map { (type: String?.some("lock_failure"), changed: date(TimeInterval($0))) }
        let events = MatterLockEvent.recent(lock: ("jammed", date(1000)), events: many)
        #expect(events.count == MatterLockEvent.limit)
        #expect(MatterLockEvent.limit == 10)
        #expect(events.first == MatterLockEvent(type: .lockJammed, date: date(1000)))
        #expect(events.last?.date == date(6))
    }

    @Test func aDevicesLockAndEventEntitiesAreFoundInTheRegistry() throws {
        let entities: [(entityId: String, deviceId: String?)] = [
            ("event.front_door_alarm", "lock-1"), ("lock.front_door", "lock-1"),
            ("sensor.front_door_battery", "lock-1"), ("lock.back_door", "lock-2"), ("event.doorbell", nil),
            ("event.front_door_operation", "lock-1"),
        ]
        let found = try #require(MatterLockEvent.entityIds(ofDevice: "lock-1", in: entities))
        #expect(found.lock == "lock.front_door")
        #expect(found.events == ["event.front_door_alarm", "event.front_door_operation"])
        #expect(MatterLockEvent.entityIds(ofDevice: "bulb", in: entities) == nil)
    }
}
