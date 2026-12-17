import Foundation

/// What a marker on a map is labelled with: the frontend's `MapCardMarkerLabelMode`.
public enum HADashboardMapLabelMode: String, Equatable, Sendable, CaseIterable {
    case name
    case state
    case attribute
    case icon
    /// A value this version of the package does not know.
    case unknown
}
