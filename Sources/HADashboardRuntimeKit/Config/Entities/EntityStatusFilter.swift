import Foundation

/// The options of the entities table's status filter (`ha-filter-states`): an entity is listed
/// when any chosen one is true of it, and every entity when none is chosen.
public enum EntityStatusFilter: String, CaseIterable, Sendable {
    case available
    case unavailable
    case enabled
    case disabled
    case visible
    case hidden
    case readOnly = "readonly"
    case restored

    /// What the table starts with: the enabled entities.
    public static let defaultSelection: Set<EntityStatusFilter> = [.enabled]
}
