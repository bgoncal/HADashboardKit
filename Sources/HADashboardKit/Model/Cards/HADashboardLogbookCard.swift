import Foundation

/// The `logbook` card: what a set of entities did over the last hours. `LogbookCardConfig` in the
/// frontend.
public struct HADashboardLogbookCard: Equatable, Sendable {
    public let title: String?
    /// The entities the card follows: its `target`'s, or the older `entities` list.
    public let entities: [String]
    public let hoursToShow: Int
    /// The theme the card is drawn in, in place of the dashboard's.
    public let theme: String?
    /// A CSS filter for each state the entity can be in, by state.
    public let stateFilter: [String]?
    public let nameDetail: HADashboardLogbookNameDetail?

    public init(value: HADashboardValue) {
        self.title = value["title"]?.stringValue
        let target = value["target"]?["entity_id"]
        self.entities = target?.stringArrayValue ?? target?.stringValue.map { [$0] }
            ?? value["entities"]?.stringArrayValue ?? []
        self.hoursToShow = value["hours_to_show"]?.intValue ?? 24
        self.theme = value["theme"]?.stringValue
        self.stateFilter = value["state_filter"]?.stringArrayValue
        self.nameDetail = value.word("name_detail", unknown: .unknown)
    }
}
