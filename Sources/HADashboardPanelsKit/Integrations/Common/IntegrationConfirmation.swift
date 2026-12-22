import Foundation

/// A question a page of an integration's panel asks before it does something, as the frontend's
/// `showConfirmationDialog` asks it: a title, what it says, the word on the button that goes
/// ahead, and whether going ahead cannot be taken back.
struct IntegrationConfirmation: Identifiable {
    let id = UUID()
    let title: String
    var text: String?
    /// The word on the button that goes ahead (`confirmText`).
    let confirm: String
    /// Whether the button is drawn as one that destroys (`destructive`).
    var isDestructive = true
    /// What going ahead does.
    let action: @MainActor () async -> Void
}
