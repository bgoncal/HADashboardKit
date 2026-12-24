import Foundation

/// What the entities table can be grouped by on a phone: the columns the frontend lets group. It
/// opens grouped by device.
public enum EntitiesTableGrouping: String, CaseIterable, Sendable {
    case none
    case device
    case area
    case integration
    case domain
    case availability
    case visibility
    case enabled
}
