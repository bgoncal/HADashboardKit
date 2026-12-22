import Foundation

/// What an automation or script editor opens on.
public enum DashboardEditorSource: Equatable {
    /// One the server keeps in its file, by its id (a script's object id): it can be changed.
    case stored(id: String)
    /// A new one, with what it starts from and the element whose list it opens on.
    case new(initial: HADashboardValue?, add: AutomationsAddElement?)
    /// One written elsewhere, by its entity: shown, and migrated at most.
    case readOnly(entityId: String)
}
