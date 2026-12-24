import Foundation

/// How a helper of the helpers page is doing.
public enum HelpersTableRowStatus: Equatable, Sendable {
    /// Its entity has a state.
    case active
    /// Its entity is disabled, so it has no state.
    case disabled
    /// Its integration's entry has no entity: it could not be set up, or still is being.
    case withoutEntity(ConfigEntryState)
}
