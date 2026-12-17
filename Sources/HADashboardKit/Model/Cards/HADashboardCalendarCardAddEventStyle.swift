import Foundation

/// What `add_event_style` of `CalendarCardConfig` can be.
public enum HADashboardCalendarCardAddEventStyle: String, Equatable, Sendable, CaseIterable {
    case below
    case onTop = "on_top"
    case header
    /// A value this version of the package does not know.
    case unknown
}
