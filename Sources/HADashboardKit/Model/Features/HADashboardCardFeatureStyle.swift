import Foundation

/// How a card feature lays its choices out: its `style`.
public enum HADashboardCardFeatureStyle: String, Equatable, Sendable, CaseIterable {
    case dropdown
    case icons
    case buttons
    case slider
    /// A value this version of the package does not know.
    case unknown
}
