import Foundation

/// The kinds of piece a line about an entity is made of: the frontend's `EntityContentType`.
public enum HADashboardEntityContentKind: String, CaseIterable, Sendable {
    case name
    case state
    case attribute
    case text
    case unknown

    /// Those a picker offers unless told otherwise.
    public static let offered: [HADashboardEntityContentKind] = [.name, .state, .attribute, .text]
}
