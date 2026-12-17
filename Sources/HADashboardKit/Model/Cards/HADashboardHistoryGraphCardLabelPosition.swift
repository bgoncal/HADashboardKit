import Foundation

/// What `label_position` of `HistoryGraphCardConfig` can be.
public enum HADashboardHistoryGraphCardLabelPosition: String, Equatable, Sendable, CaseIterable {
    case side
    case below
    /// A value this version of the package does not know.
    case unknown
}
