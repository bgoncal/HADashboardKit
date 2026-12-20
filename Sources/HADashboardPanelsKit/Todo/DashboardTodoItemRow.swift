import HADashboardUIKit
import SwiftUI

/// An item of a to-do list, drawn by the design system's ``HATodoItemRow``: what it is, its
/// description, and when it is due, written in the server's language and zone, as "Today" for a day
/// that is today, and in the warning colour once it is late.
struct DashboardTodoItemRow: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let item: TodoItem
    /// Ticks it off or back on; `nil` where the list cannot change its items.
    let onToggle: (() -> Void)?

    var body: some View {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        return HATodoItemRow(
            summary: item.summary,
            description: item.description,
            due: item.due.map { dueText($0, calendar: calendar) },
            isOverdue: item.isOverdue(now: Date(), calendar: calendar),
            isCompleted: item.status.isCompleted,
            onToggle: onToggle
        )
    }

    /// A day as "Today" or its date, a moment as its date and time.
    private func dueText(_ due: TodoItemDue, calendar: Calendar) -> String {
        let language = context.presenter.language
        switch due {
        case let .date(components):
            guard let date = calendar.date(from: components) else {
                return ""
            }
            if calendar.isDateInToday(date) {
                return strings.todoToday
            }
            return date.formatted(Date.FormatStyle(
                date: .abbreviated,
                time: .omitted,
                locale: language,
                calendar: calendar
            ))
        case let .dateTime(date):
            var style = Date.FormatStyle(date: .abbreviated, time: .shortened, locale: language, calendar: calendar)
            style.timeZone = calendar.timeZone
            return date.formatted(style)
        }
    }
}

#Preview {
    List {
        DashboardTodoItemRow(
            item: TodoItem(uid: "1", summary: "Milk", due: .date(DateComponents(year: 2026, month: 12, day: 17))),
            onToggle: {}
        )
        DashboardTodoItemRow(item: TodoItem(uid: "2", summary: "Bread", status: .completed), onToggle: {})
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
