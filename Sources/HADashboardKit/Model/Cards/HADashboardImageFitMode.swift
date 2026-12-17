import Foundation

/// What `fit_mode` of `PictureEntityCardConfig` can be.
public enum HADashboardImageFitMode: String, Equatable, Sendable, CaseIterable {
    case cover
    case contain
    case fill
    /// A value this version of the package does not know.
    case unknown
}
