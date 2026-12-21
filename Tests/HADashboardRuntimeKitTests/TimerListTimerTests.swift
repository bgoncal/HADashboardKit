import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// The timers of a timer list, counted and ordered as the frontend's `data/timer_list.ts` does.
struct TimerListTimerTests {
    /// Wednesday 16 December 2026, noon UTC.
    private static let now = Date(timeIntervalSince1970: 1_797_422_400)

    private static func timer(_ id: String, _ status: String, _ extra: [String: Any] = [:]) -> TimerListTimer? {
        TimerListTimer(value: HADashboardValue(any: [
            "timer_id": id, "status": status, "created_duration": 600, "total_duration": 600,
        ].merging(extra) { $1 }))
    }

    @Test func aTimerIsReadAsTheServerSendsIt() {
        let timer = Self.timer("a", "active", ["name": "Pasta", "finishes_at": "2026-12-16T12:05:00.500+00:00"])
        #expect(timer?.name == "Pasta")
        #expect(timer?.remaining(now: Self.now) == 300.5)
        #expect(timer?.fraction(now: Self.now) == 300.5 / 600)
        #expect(Self.timer("b", "snoozed")?.status == .unknown)
        #expect(TimerListTimer(value: ["status": "active"]) == nil)
    }

    @Test func whatIsLeftIsKeptWhilePausedAndNoneOnceEnded() {
        #expect(Self.timer("a", "paused", ["paused_remaining": 42])?.remaining(now: Self.now) == 42)
        #expect(Self.timer("a", "finished")?.remaining(now: Self.now) == 0)
    }

    @Test func finishedTimersShowForFiveMinutesAndCancelledOnesNever() {
        #expect(Self.timer("a", "finished", ["ended_at": "2026-12-16T11:56:00Z"])?.isVisible(now: Self.now) == true)
        #expect(Self.timer("a", "finished", ["ended_at": "2026-12-16T11:54:00Z"])?.isVisible(now: Self.now) == false)
        #expect(Self.timer("a", "cancelled", ["ended_at": "2026-12-16T11:59:00Z"])?.isVisible(now: Self.now) == false)
    }

    @Test func finishedComeFirstThenRunningThenPausedSoonestFirst() {
        let timers = [
            Self.timer("paused", "paused", ["paused_remaining": 10]),
            Self.timer("later", "active", ["finishes_at": "2026-12-16T12:30:00Z"]),
            Self.timer("sooner", "active", ["finishes_at": "2026-12-16T12:01:00Z"]),
            Self.timer("done", "finished", ["ended_at": "2026-12-16T11:59:00Z"]),
            Self.timer("gone", "cancelled"),
        ].compactMap { $0 }
        #expect(TimerListTimer.shown(timers, now: Self.now).map(\.timerId) == ["done", "sooner", "later", "paused"])
    }

    @Test(arguments: [(0.0, "0:00"), (35, "0:35"), (593, "9:53"), (3725, "1:02:05"), (59.2, "1:00")])
    func whatIsLeftIsWrittenAsAClock(seconds: Double, text: String) {
        #expect(TimerListTimer.remainingText(seconds) == text)
    }

    @Test func messagesAreAppliedToTheTimers() {
        var timers = TimerListMessage.applying(
            ["type": "timers", "timers": [["timer_id": "a"], ["timer_id": "b"]]],
            to: []
        )
        timers = TimerListMessage.applying(
            ["type": "change", "event_type": "paused", "timer": ["timer_id": "a", "status": "paused"]],
            to: timers
        )
        timers = TimerListMessage.applying(
            ["type": "change", "event_type": "removed", "timer": ["timer_id": "b"]],
            to: timers
        )
        timers = TimerListMessage.applying(
            ["type": "change", "event_type": "created", "timer": ["timer_id": "c"]],
            to: timers
        )
        #expect(timers.compactMap { $0["timer_id"]?.stringValue } == ["a", "c"])
        #expect(timers.first?["status"]?.stringValue == "paused")
    }

    @Test func theServicesAreTheDomains() {
        #expect(TimerListService.allCases.map(\.rawValue) == [
            "create_timer", "add_time", "pause_timer", "unpause_timer", "cancel_timer", "remove_timer",
        ])
        #expect(TimerListTimerStatus.allCases.map(\.rawValue) == [
            "active",
            "paused",
            "finished",
            "cancelled",
            "unknown",
        ])
        #expect(TimerListFeature.allCases.map(\.rawValue) == [1, 2, 4, 8, 16, 32])
    }
}
