/// The kinds of things a dashboard is made of (`LovelaceItemKind`), with the keys they are kept
/// under in a configuration.
public enum DashboardItemKind: String, CaseIterable, Sendable {
    case view
    case section
    case card
    case badge

    /// `LIST_KEYS`: what a list under this key holds.
    init?(list key: String) {
        switch key {
        case "views": self = .view
        case "sections": self = .section
        case "cards": self = .card
        case "badges": self = .badge
        default: return nil
        }
    }

    /// `SLOT_KEYS`: what a key that holds a single thing holds.
    init?(slot key: String) {
        guard key == "card" else {
            return nil
        }
        self = .card
    }

    /// The key of the list things of this kind are kept in.
    public var listKey: DashboardConfigPath.Segment {
        switch self {
        case .view: "views"
        case .section: "sections"
        case .card: "cards"
        case .badge: "badges"
        }
    }
}
