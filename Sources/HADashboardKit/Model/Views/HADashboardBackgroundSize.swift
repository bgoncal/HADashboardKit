import Foundation

/// How a background picture is sized to its view: the CSS `background-size` it is given.
public enum HADashboardBackgroundSize: String, Equatable, Sendable, CaseIterable {
    case auto
    case cover
    case contain
    /// A value this version of the package does not know.
    case unknown
}
