/// Whether the server has the dashboard as it is being edited.
public enum DashboardEditSaveState: Equatable, Sendable {
    case saved
    case saving
    /// The server refused it, with what it said. The edits are kept, and tried again with the next one.
    case failed(String?)
    /// Somebody else changed the dashboard since it was read. Nothing is saved until the user chose
    /// between the two.
    case changedElsewhere
}
