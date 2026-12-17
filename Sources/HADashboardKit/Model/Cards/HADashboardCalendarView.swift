import Foundation

/// How a calendar lays its days out: the frontend's `FullCalendarView`.
public enum HADashboardCalendarView: String, Equatable, Sendable, CaseIterable {
    case dayGridMonth
    case dayGridWeek
    case dayGridDay
    case listWeek
    /// A value this version of the package does not know.
    case unknown
}
