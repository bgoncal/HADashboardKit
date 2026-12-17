import Foundation

/// Whether a background picture moves with the view's content or stays put behind it.
public enum HADashboardBackgroundAttachment: String, Equatable, Sendable, CaseIterable {
    case scroll
    case fixed
    /// A value this version of the package does not know.
    case unknown
}
