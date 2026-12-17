import Foundation

/// What `add_event_size` of `CalendarCardConfig` can be.
public enum HADashboardCalendarCardAddEventSize: String, Equatable, Sendable, CaseIterable {
    case small
    case medium
    case large
    /// A value this version of the package does not know.
    case unknown
}
