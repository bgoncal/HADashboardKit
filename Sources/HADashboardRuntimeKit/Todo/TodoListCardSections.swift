import Foundation

/// The items of a `todo-list` card in the groups it draws them in, each in the card's order and
/// only those due in its period: the frontend's `_getUncheckedItems`, `_getItemsWithoutStatus` and
/// `_getCheckedItems`.
public struct TodoListCardSections: Equatable, Sendable {
    /// Those still to do.
    public let unchecked: [TodoItem]
    /// Those with no status the app knows, which the frontend lists apart as "No status".
    public let noStatus: [TodoItem]
    /// Those done.
    public let checked: [TodoItem]

    public init(
        items: [TodoItem],
        order: HADashboardTodoListDisplayOrder?,
        dueWithin period: HADashboardCalendarPeriod?,
        now: Date,
        calendar: Calendar
    ) {
        let end = period.flatMap { Self.end(of: $0, from: now, calendar: calendar) }
        let shown = items.filter { item in
            guard let end else {
                return true
            }
            guard let deadline = Self.deadline(of: item, calendar: calendar) else {
                return false
            }
            return deadline <= end
        }
        let sorted = Self.sorted(shown, by: order, calendar: calendar)
        self.unchecked = sorted.filter { $0.status == .needsAction }
        self.noStatus = sorted.filter { $0.status == .unknown }
        self.checked = sorted.filter(\.status.isCompleted)
    }

    /// When an item is due by, as the card counts it: the last moment of its day for a day.
    public static func deadline(of item: TodoItem, calendar: Calendar) -> Date? {
        switch item.due {
        case .date:
            item.due?.deadline(calendar: calendar).map { $0.addingTimeInterval(-0.001) }
        case let .dateTime(date):
            date
        case nil:
            nil
        }
    }

    /// The end of the period the card shows items due in: the end of today, this week, this month
    /// or this year, `offset` of them later. `nil` for a period the frontend does not know.
    static func end(of period: HADashboardCalendarPeriod, from now: Date, calendar: Calendar) -> Date? {
        let unit: Calendar.Component
        switch period.period {
        case "day": unit = .day
        case "week": unit = .weekOfYear
        case "month": unit = .month
        case "year": unit = .year
        default: return nil
        }
        guard let interval = calendar.dateInterval(of: unit, for: now) else {
            return nil
        }
        let end = interval.end.addingTimeInterval(-0.001)
        return calendar.date(byAdding: unit, value: Int(period.offset ?? 0), to: end)
    }

    /// The items in the card's order: the list's own, by name, or by when they are due, those with
    /// no date after the rest when rising and before them when falling.
    static func sorted(
        _ items: [TodoItem],
        by order: HADashboardTodoListDisplayOrder?,
        calendar: Calendar
    ) -> [TodoItem] {
        switch order {
        case .alphaAsc, .alphaDesc:
            let rising = order == .alphaAsc
            return items.sorted { lhs, rhs in
                let comparison = lhs.summary.localizedCaseInsensitiveCompare(rhs.summary)
                return rising ? comparison == .orderedAscending : comparison == .orderedDescending
            }
        case .duedateAsc, .duedateDesc:
            let rising = order == .duedateAsc
            return items.enumerated().sorted { lhs, rhs in
                let lhsDue = deadline(of: lhs.element, calendar: calendar) ?? .distantFuture
                let rhsDue = deadline(of: rhs.element, calendar: calendar) ?? .distantFuture
                guard lhsDue != rhsDue else {
                    // A stable sort, as the frontend's.
                    return lhs.offset < rhs.offset
                }
                return rising ? lhsDue < rhsDue : lhsDue > rhsDue
            }.map(\.element)
        default:
            return items
        }
    }
}
