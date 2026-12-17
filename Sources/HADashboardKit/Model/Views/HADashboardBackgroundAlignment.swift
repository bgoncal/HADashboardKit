import Foundation

/// Where a background picture is put in its view: the CSS `background-position` it is given.
public enum HADashboardBackgroundAlignment: String, Equatable, Sendable, CaseIterable {
    case topLeft = "top left"
    case topCenter = "top center"
    case topRight = "top right"
    case centerLeft = "center left"
    case center
    case centerRight = "center right"
    case bottomLeft = "bottom left"
    case bottomCenter = "bottom center"
    case bottomRight = "bottom right"
    /// A value this version of the package does not know.
    case unknown
}
