import HADashboardRuntimeKit
import Testing

/// The events tool's rules, against `event-subscribe-card.ts` and `events-list.ts`.
@Suite
struct ServerEventTests {
    private let event: HADashboardValue = [
        "event_type": "state_changed",
        "data": [
            "entity_id": "light.kitchen",
            "new_state": ["state": "on", "attributes": ["brightness": 180, "dimmable": true]],
            "areas": ["kitchen", "hall", .null],
        ],
    ]

    // MARK: Filter

    @Test(arguments: ["", "light.kit", "brightness", "180", "true", "null", "hall", "new_state", "changed"])
    func aTextIsFoundInAnyKeyOrValue(text: String) {
        #expect(ServerEventFilter(text).matches(event))
    }

    @Test(arguments: ["Kitchen", "light.hall", "181", "false", "kitchen on"])
    func anEventWithoutTheTextIsLeftOut(text: String) {
        #expect(!ServerEventFilter(text).matches(event))
    }

    @Test
    func aPositionInAListCountsAsAKey() {
        #expect(ServerEventFilter("1").matches(["areas": ["kitchen", "hall"]]))
        #expect(!ServerEventFilter("2").matches(["areas": ["kitchen", "hall"]]))
    }

    // MARK: Log

    @Test
    func eventsAreNumberedInTheOrderTheyComeAndListedNewestFirst() {
        var log = ServerEventLog()
        #expect(log.isEmpty)
        for value in ["a", "b", "c"] {
            log.receive(["value": .string(value)], filter: ServerEventFilter(""))
        }
        #expect(log.entries.map(\.id) == [3, 2, 1])
        #expect(log.entries.map { $0.value["value"]?.stringValue } == ["c", "b", "a"])
        #expect(!log.hasRolledOver)
    }

    @Test
    func whatTheFilterLeavesOutIsCountedAndNotNumbered() {
        var log = ServerEventLog()
        let filter = ServerEventFilter("light")
        log.receive(["id": "switch.fan"], filter: filter)
        log.receive(["id": "light.desk"], filter: filter)
        #expect(log.entries.map(\.id) == [1])
        #expect(log.ignoredCount == 1)
    }

    @Test
    func onlyTheNewestHundredAreKept() {
        var log = ServerEventLog()
        for number in 1...ServerEventLog.maximumCount {
            log.receive(["number": .number(Double(number))], filter: ServerEventFilter(""))
        }
        #expect(!log.hasRolledOver)
        log.receive(["number": 101], filter: ServerEventFilter(""))
        #expect(log.entries.count == 100)
        #expect(log.entries.first?.id == 101)
        #expect(log.entries.last?.id == 2)
        #expect(log.hasRolledOver)
    }

    @Test
    func clearingStartsOver() {
        var log = ServerEventLog()
        log.receive(["id": "a"], filter: ServerEventFilter("b"))
        log.receive(["id": "b"], filter: ServerEventFilter("b"))
        log.clear()
        #expect(log == ServerEventLog())
        log.receive(["id": "b"], filter: ServerEventFilter("b"))
        #expect(log.entries.map(\.id) == [1])
    }

    // MARK: Listeners

    @Test
    func listenersAreListedByName() {
        #expect(SystemPagesServerRequest.eventListeners.call == .get("/api/events"))
        #expect(ServerEventListener.list(from: [
            ["event": "state_changed", "listener_count": 6],
            ["listener_count": 2],
            ["event": "call_service"],
        ]) == [
            ServerEventListener(event: "call_service", listenerCount: 0),
            ServerEventListener(event: "state_changed", listenerCount: 6),
        ])
        #expect(ServerEventListener.list(from: .null).isEmpty)
    }
}
