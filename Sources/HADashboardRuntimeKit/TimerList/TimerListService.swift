import Foundation

/// The actions of the `timer_list` domain a timer list card calls.
public enum TimerListService: String, CaseIterable, Sendable {
    case createTimer = "create_timer"
    case addTime = "add_time"
    case pauseTimer = "pause_timer"
    case unpauseTimer = "unpause_timer"
    case cancelTimer = "cancel_timer"
    case removeTimer = "remove_timer"

    /// The call, on a list and with what it is sent with: `data/timer_list.ts`.
    public func call(entityId: String, data: [String: HADashboardValue]) -> HADashboardServiceCall {
        HADashboardServiceCall(
            domain: "timer_list",
            service: rawValue,
            target: ["entity_id": .string(entityId)],
            data: .object(data)
        )
    }
}
