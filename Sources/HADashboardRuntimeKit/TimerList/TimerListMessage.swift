import Foundation

/// The messages of `timer_list/item/subscribe`, for whoever follows a timer list for a dashboard:
/// all the timers first, then one change at a time (`applyTimerListMessage`).
public enum TimerListMessage {
    /// The timers after a message: those it sends, or those before it with its timer added,
    /// replaced or removed.
    public static func applying(_ message: HADashboardValue, to timers: [HADashboardValue]) -> [HADashboardValue] {
        if message["type"]?.stringValue == "timers" {
            return message["timers"]?.arrayValue ?? []
        }
        guard let timer = message["timer"], let timerId = timer["timer_id"]?.stringValue else {
            return timers
        }
        if message["event_type"]?.stringValue == "removed" {
            return timers.filter { $0["timer_id"]?.stringValue != timerId }
        }
        guard timers.contains(where: { $0["timer_id"]?.stringValue == timerId }) else {
            return timers + [timer]
        }
        return timers.map { $0["timer_id"]?.stringValue == timerId ? timer : $0 }
    }
}
