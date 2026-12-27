import Foundation

/// A card of a dashboard: the frontend's `LovelaceCardConfig`.
public struct HADashboardCard: Equatable, Sendable, Identifiable {
    /// Unique among the cards of one section, and the same for the same card after the dashboard
    /// is generated again, so a list of cards keeps each card's identity.
    public let id: String
    /// The card's place in the list it is written in, for whoever edits the configuration. A card
    /// that is not written in a list has none: the heading made of a section's `title`, or the
    /// single card of a conditional one.
    public let configIndex: Int?
    /// The card's `type`, as written: `tile`, `heading`, `custom:mushroom-light-card`.
    public let type: String
    public let content: HADashboardCardContent
    /// The card's own `grid_options`, as written. The size a card ends up with also depends on
    /// what its type asks for, which is for whoever lays the cards out to say.
    public let gridOptions: HADashboardGridOptions
    public let visibility: [HADashboardCondition]
    /// A strategy can hand back a card it wants left out.
    public let isDisabled: Bool
    /// Where the card goes in a view that places its cards itself: a `sidebar` view's
    /// `position: sidebar`, or what a custom layout reads.
    public let viewLayout: HADashboardValue?
    /// The whole configuration, for what the typed model does not carry.
    public let raw: HADashboardValue

    init(value: HADashboardValue, index: Int, configIndex: Int? = nil) {
        self.configIndex = configIndex
        self.type = value["type"]?.stringValue ?? ""
        self.content = HADashboardCardContent(type: type, value: value)
        self.gridOptions = HADashboardGridOptions(card: value)
        self.visibility = HADashboardCondition.list(from: value["visibility"])
        self.isDisabled = value["disabled"]?.boolValue ?? false
        self.viewLayout = value["view_layout"]
        self.raw = value
        let subject = value["entity"]?.stringValue ?? value["area"]?.stringValue
            ?? value["summary"]?.stringValue ?? value["heading"]?.stringValue ?? ""
        self.id = "\(index):\(type):\(subject)"
    }

    static func list(from value: HADashboardValue?) -> [HADashboardCard] {
        (value?.arrayValue ?? []).enumerated().map { index, card in
            HADashboardCard(value: card, index: index, configIndex: index)
        }
    }

    /// The entity the card is about, for the cards that are about one.
    public var entityId: String? {
        raw["entity"]?.stringValue
    }
}
