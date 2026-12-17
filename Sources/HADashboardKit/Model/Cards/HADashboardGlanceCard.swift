import Foundation

/// The `glance` card: several entities side by side, each an icon between its name and state.
/// `GlanceCardConfig` in the frontend.
public struct HADashboardGlanceCard: Equatable, Sendable {
    public let title: String?
    /// The entities, in order. An entry that names none is not valid in the frontend either and
    /// is left out; the card's raw configuration still has it.
    public let entities: [HADashboardEntityRow]
    public let showsName: Bool
    public let showsIcon: Bool
    public let showsState: Bool
    /// `nil` when the card does not say: as many as there are entities, up to five.
    public let columns: Int?
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    /// The deprecated way to ask for the state's colour, which `color` replaced.
    public let usesStateColor: Bool?
    public let color: String?

    public init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        let entities = value["entities"]?.arrayValue ?? []
        self.entities = entities.enumerated().compactMap { index, row in
            HADashboardEntityRow(value: row, index: index)
        }
        self.showsName = value["show_name"]?.boolValue ?? true
        self.showsIcon = value["show_icon"]?.boolValue ?? true
        self.showsState = value["show_state"]?.boolValue ?? true
        self.columns = value["columns"]?.intValue
        self.theme = value["theme"]?.stringValue
        self.usesStateColor = value["state_color"]?.boolValue
        self.color = value["color"]?.stringValue
    }
}
