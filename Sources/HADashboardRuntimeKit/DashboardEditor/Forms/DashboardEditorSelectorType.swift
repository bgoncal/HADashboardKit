import HADashboardKit

/// The fields only the dashboard editor has, each an editor of its own rather than one value: read
/// as selectors so that a form names them like any other, and drawn by the editor's screens.
public enum DashboardEditorSelectorType: String, CaseIterable, Sendable {
    /// A list of rows, each opening the editor of its kind: a card's entities, a heading's badges.
    case rows = "dashboard_rows"
    /// The cards of a stack or a grid.
    case cards = "dashboard_cards"
    /// The one card a conditional card shows.
    case card = "dashboard_card"
    /// What an entities card draws over or under its rows.
    case headerFooter = "dashboard_header_footer"
    /// The buttons of an area's controls.
    case areaControls = "dashboard_area_controls"
    /// The people a condition is about, picked from the server's users.
    case users = "dashboard_users"
    /// Words between the fields, which ask for nothing.
    case info = "dashboard_info"
    /// The kinds of entities an automatic section shows.
    case entityTypes = "dashboard_entity_types"
    /// How many sections a view puts beside each other.
    case maxColumns = "dashboard_max_columns"
    case unknown

    func mismatch(of value: HADashboardValue) -> DashboardConfigValueKind? {
        switch self {
        case .rows, .cards, .areaControls, .users, .entityTypes: value.arrayValue == nil ? .array : nil
        case .card, .headerFooter: value.objectValue == nil ? .object : nil
        case .maxColumns: value.doubleValue == nil ? .number : nil
        case .info, .unknown: nil
        }
    }
}
