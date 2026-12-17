import Foundation

/// What `name_detail` of `LogbookCardConfig` can be.
public enum HADashboardLogbookNameDetail: String, Equatable, Sendable, CaseIterable {
    case auto
    case none
    case entity
    case device
    case area
    /// A value this version of the package does not know.
    case unknown
}
