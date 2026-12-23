/// The tabs of a visual editor, by the frontend's names for them.
public enum DashboardConfigFormTabKind: String, CaseIterable, Sendable {
    /// The one tab of an editor that has not been split.
    case config
    case essentials
    case appearance
    /// The cards a stack holds, the card a condition shows, and what it is shown on.
    case cards
    case card
    case conditions
    case layout
    case extras
    case visibility
    /// What an automatic section is filled with.
    case strategy
    /// The tabs of a view.
    case settings
    case background
}
