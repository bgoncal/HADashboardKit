/// What an address leads to (`getPathTarget`).
public enum DashboardPathTarget: Hashable, Sendable {
    /// Something in a list, such as a card.
    case item
    /// A list of things, such as a section's cards.
    case list
    /// The place of a single thing, such as the card in a view's header.
    case slot
    /// Anything else, such as the header itself.
    case node
}
