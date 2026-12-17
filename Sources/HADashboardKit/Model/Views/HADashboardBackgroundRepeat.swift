import Foundation

/// Whether a background picture is tiled.
public enum HADashboardBackgroundRepeat: String, Equatable, Sendable, CaseIterable {
    case `repeat`
    case noRepeat = "no-repeat"
    /// A value this version of the package does not know.
    case unknown
}
