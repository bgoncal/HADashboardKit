import Foundation

/// A timer of a timer list (`TimerListTimer` of `timer_list/item/subscribe`), and how the frontend
/// counts and writes what is left of it.
public struct TimerListTimer: Identifiable, Equatable, Sendable {
    public var id: String {
        timerId
    }

    public let timerId: String
    public let name: String?
    public let status: TimerListTimerStatus
    /// The seconds it was started with, and those it runs for with the time added since.
    public let createdDuration: Double
    public let totalDuration: Double
    public let finishesAt: Date?
    public let pausedRemaining: Double?
    public let endedAt: Date?

    public init(
        timerId: String,
        name: String? = nil,
        status: TimerListTimerStatus,
        createdDuration: Double,
        totalDuration: Double,
        finishesAt: Date? = nil,
        pausedRemaining: Double? = nil,
        endedAt: Date? = nil
    ) {
        self.timerId = timerId
        self.name = name
        self.status = status
        self.createdDuration = createdDuration
        self.totalDuration = totalDuration
        self.finishesAt = finishesAt
        self.pausedRemaining = pausedRemaining
        self.endedAt = endedAt
    }

    /// Reads one timer as the server sends it.
    public init?(value: HADashboardValue) {
        guard let timerId = value["timer_id"]?.stringValue else {
            return nil
        }
        self.init(
            timerId: timerId,
            name: value["name"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 },
            status: TimerListTimerStatus(value: value["status"]?.stringValue),
            createdDuration: value["created_duration"]?.doubleValue ?? 0,
            totalDuration: value["total_duration"]?.doubleValue ?? 0,
            finishesAt: Self.date(value["finishes_at"]?.stringValue),
            pausedRemaining: value["paused_remaining"]?.doubleValue,
            endedAt: Self.date(value["ended_at"]?.stringValue)
        )
    }

    private static func date(_ text: String?) -> Date? {
        guard let text else {
            return nil
        }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: text) {
            return date
        }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: text)
    }

    /// The seconds left: counted down to when it finishes while it runs, kept while it is paused,
    /// none once it has ended (`timerListTimerRemaining`).
    public func remaining(now: Date) -> Double {
        switch status {
        case .active:
            finishesAt.map { max(0, $0.timeIntervalSince(now)) } ?? 0
        case .paused:
            pausedRemaining ?? 0
        case .finished, .cancelled, .unknown:
            0
        }
    }

    /// What is left of it, from 0 to 1, for its bar.
    public func fraction(now: Date) -> Double {
        totalDuration > 0 ? min(1, remaining(now: now) / totalDuration) : 0
    }

    /// Whether a list shows it: running, paused, or finished in the last five minutes
    /// (`timerListTimerVisible`).
    public func isVisible(now: Date) -> Bool {
        switch status {
        case .active, .paused:
            true
        case .finished:
            endedAt.map { now.timeIntervalSince($0) < 5 * 60 } ?? false
        case .cancelled, .unknown:
            false
        }
    }

    /// The timers a list shows, finished first, then running, then paused, each soonest to finish
    /// first (`sortTimerListTimers`).
    public static func shown(_ timers: [TimerListTimer], now: Date) -> [TimerListTimer] {
        timers.filter { $0.isVisible(now: now) }
            .enumerated()
            .sorted { lhs, rhs in
                if lhs.element.status.order != rhs.element.status.order {
                    return lhs.element.status.order < rhs.element.status.order
                }
                let lhsRemaining = lhs.element.remaining(now: now)
                let rhsRemaining = rhs.element.remaining(now: now)
                return lhsRemaining == rhsRemaining ? lhs.offset < rhs.offset : lhsRemaining < rhsRemaining
            }
            .map(\.element)
    }

    /// "9:53" or "1:02:05": minutes always, hours when there are any, no leading zero on the
    /// first (`formatTimerListRemaining`).
    public static func remainingText(_ remaining: Double) -> String {
        let total = Int(remaining.rounded(.up))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = String(format: "%02d", total % 60)
        return hours > 0 ? "\(hours):\(String(format: "%02d", minutes)):\(seconds)" : "\(minutes):\(seconds)"
    }
}
