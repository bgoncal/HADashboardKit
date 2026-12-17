import Foundation

public extension HADashboardCondition {
    /// Whether the condition holds: a port of the frontend's `checkConditionsMet` for one condition.
    func isMet(in context: HADashboardConditionContext) -> Bool {
        switch self {
        case let .state(entity, attribute, state, stateNot):
            return Self.checkState(
                entity: entity ?? context.entityId,
                attribute: attribute,
                state: state,
                stateNot: stateNot,
                context: context
            )
        case let .numericState(entity, attribute, above, below):
            guard let entityId = entity ?? context.entityId else {
                return false
            }
            let text = attribute.map { context.attribute(entityId, $0) } ?? context.state(entityId)
            guard let text, let value = Double(text) else {
                return false
            }
            return (above.map { value > $0 } ?? true) && (below.map { value < $0 } ?? true)
        case let .screen(mediaQuery):
            guard let mediaQuery, let width = context.screenWidth else {
                return false
            }
            return HADashboardMediaQuery(mediaQuery).matches(width: width)
        case let .viewColumns(lower, upper):
            guard let columns = context.viewColumns else {
                return true
            }
            return (lower.map { columns >= $0 } ?? true) && (upper.map { columns <= $0 } ?? true)
        case let .user(ids):
            guard let userId = context.userId else {
                return false
            }
            return ids.contains(userId)
        case let .and(conditions):
            return conditions.areMet(in: context)
        case let .or(conditions):
            // An `or` with nothing in it does not hold, which is what the editor leaves behind
            // until its first condition is added.
            return conditions.contains { $0.isMet(in: context) }
        case let .not(conditions):
            // "Not all of them": the frontend negates the whole list, not each condition.
            return !conditions.areMet(in: context)
        case let .time(after, before, weekdays):
            guard let now = context.now else {
                return false
            }
            return Self.checkTime(
                after: after,
                before: before,
                weekdays: weekdays,
                now: now,
                calendar: context.calendar
            )
        case .location, .unknown:
            // Where the user is takes their person, its zones and the registries to tell, which
            // this package does not have.
            return false
        }
    }

    private static let unknownState = "unknown"

    /// The days of the week as a `time` condition names them, Sunday first as a calendar counts.
    private static let weekdayNames = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"]

    /// Seconds since midnight of a time written `HH:MM` or `HH:MM:SS`.
    private static func seconds(of time: String) -> Int? {
        let parts = time.split(separator: ":").map { Int($0) }
        guard parts.count == 2 || parts.count == 3, let hours = parts[0], let minutes = parts[1] else {
            return nil
        }
        return hours * 3600 + minutes * 60 + (parts.count == 3 ? parts[2] ?? 0 : 0)
    }

    /// A port of the frontend's `checkTimeInRange`: the time of day is from `after` to `before`,
    /// both included, over midnight when the window ends before it starts, on one of the days.
    private static func checkTime(
        after: String?,
        before: String?,
        weekdays: [String],
        now: Date,
        calendar: Calendar
    ) -> Bool {
        let parts = calendar.dateComponents([.weekday, .hour, .minute, .second], from: now)
        if !weekdays.isEmpty {
            let today = weekdayNames[((parts.weekday ?? 1) - 1) % 7]
            guard weekdays.contains(today) else {
                return false
            }
        }
        let time = (parts.hour ?? 0) * 3600 + (parts.minute ?? 0) * 60 + (parts.second ?? 0)
        let start = after.flatMap(seconds(of:))
        let end = before.flatMap(seconds(of:))
        switch (start, end) {
        case let (start?, end?):
            return start <= end ? time >= start && time <= end : time >= start || time <= end
        case let (start?, nil):
            return time >= start
        case let (nil, end?):
            return time <= end
        case (nil, nil):
            return true
        }
    }

    private static func checkState(
        entity: String?,
        attribute: String?,
        state: [String]?,
        stateNot: [String]?,
        context: HADashboardConditionContext
    ) -> Bool {
        let current: String
        if let entity, let entityState = context.state(entity) {
            if let attribute {
                current = context.attribute(entity, attribute) ?? unknownState
            } else {
                current = entityState
            }
        } else {
            current = unknownState
        }
        // A value may name another entity, whose state is then what is compared against.
        func expanded(_ values: [String]) -> [String] {
            values + values.compactMap { $0.contains(".") ? context.state($0) : nil }
        }
        if let state {
            return expanded(state).contains(current)
        }
        if let stateNot {
            return !expanded(stateNot).contains(current)
        }
        // Neither `state` nor `state_not`: an incomplete condition never holds.
        return false
    }
}

public extension [HADashboardCondition] {
    /// Whether every condition holds, which is how a `visibility` list reads. An empty list holds.
    func areMet(in context: HADashboardConditionContext) -> Bool {
        allSatisfy { $0.isMet(in: context) }
    }
}
