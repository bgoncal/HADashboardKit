import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// How a `todo-list` card groups, orders and filters its items, as `hui-todo-list-card` does.
struct TodoListCardSectionsTests {
    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        calendar.firstWeekday = 2
        return calendar
    }()

    /// Wednesday 16 December 2026, noon UTC.
    private static let now = Date(timeIntervalSince1970: 1_797_422_400)

    private static let items = [
        TodoItem(uid: "b", summary: "bread", due: .date(DateComponents(year: 2026, month: 12, day: 20))),
        TodoItem(uid: "a", summary: "Apples", due: .date(DateComponents(year: 2026, month: 12, day: 16))),
        TodoItem(uid: "c", summary: "Cheese"),
        TodoItem(
            uid: "d",
            summary: "Dates",
            status: .completed,
            due: .date(DateComponents(year: 2027, month: 1, day: 2))
        ),
        TodoItem(uid: "e", summary: "Eggs", status: .unknown),
    ]

    private func sections(
        order: HADashboardTodoListDisplayOrder? = nil,
        period: HADashboardCalendarPeriod? = nil
    ) -> TodoListCardSections {
        TodoListCardSections(items: Self.items, order: order, dueWithin: period, now: Self.now, calendar: Self.calendar)
    }

    private func period(_ yaml: String) throws -> HADashboardCalendarPeriod? {
        guard case let .todoList(card) = try HADashboardParser.card(yaml: "type: todo-list\n\(yaml)").content else {
            return nil
        }
        return card.dueDatePeriod
    }

    @Test func itemsAreGroupedByStatusInTheListsOrder() {
        let sections = sections()
        #expect(sections.unchecked.map(\.uid) == ["b", "a", "c"])
        #expect(sections.noStatus.map(\.uid) == ["e"])
        #expect(sections.checked.map(\.uid) == ["d"])
    }

    @Test func byNameIgnoresCase() {
        #expect(sections(order: .alphaAsc).unchecked.map(\.uid) == ["a", "b", "c"])
        #expect(sections(order: .alphaDesc).unchecked.map(\.uid) == ["c", "b", "a"])
    }

    @Test func byDueDatePutsTheUndatedLastRisingAndFirstFalling() {
        #expect(sections(order: .duedateAsc).unchecked.map(\.uid) == ["a", "b", "c"])
        #expect(sections(order: .duedateDesc).unchecked.map(\.uid) == ["c", "b", "a"])
    }

    @Test func aPeriodKeepsOnlyWhatIsDueInIt() throws {
        let today = try sections(period: period("due_date_period:\n  calendar:\n    period: day"))
        #expect(today.unchecked.map(\.uid) == ["a"])
        #expect(today.checked.isEmpty)
        let thisWeek = try sections(period: period("due_date_period:\n  calendar:\n    period: week"))
        #expect(thisWeek.unchecked.map(\.uid) == ["b", "a"])
        let nextMonth = try sections(period: period("due_date_period:\n  calendar:\n    period: month\n    offset: 1"))
        #expect(nextMonth.checked.map(\.uid) == ["d"])
    }

    @Test func aPeriodNotKnownShowsEverything() throws {
        let sections = try sections(period: period("due_date_period:\n  calendar:\n    period: decade"))
        #expect(sections.unchecked.count == 3)
    }

    @Test func aDayIsDueByItsLastMoment() {
        let deadline = TodoListCardSections.deadline(of: Self.items[1], calendar: Self.calendar)
        #expect(deadline.map { Self.calendar.isDate($0, inSameDayAs: Self.now) } == true)
        #expect(deadline.map { $0 > Self.now } == true)
    }
}
