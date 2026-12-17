import Foundation

/// Which of the zones a person is in a `location` condition looks at: the frontend's
/// `LocationMatchMode`.
public enum HADashboardLocationMatchMode: String, Equatable, Sendable, CaseIterable {
    /// Every zone the person is in, a zone inside another included.
    case anyZone = "any_zone"
    /// Only the zone shown as the person's state.
    case activeZone = "active_zone"
    case unknown
}
