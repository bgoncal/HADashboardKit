import Foundation

/// What a line about an entity says when nothing is set: the frontend's `EntityContentDefault`.
public enum HADashboardEntityContentDefault: String, CaseIterable, Sendable {
    case name
    case state
    case unknown
}
