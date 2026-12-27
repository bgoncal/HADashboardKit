import Foundation

/// A section of a `sections` view: the frontend's `LovelaceSectionConfig`.
public struct HADashboardSection: Equatable, Sendable, Identifiable {
    public let id: String
    /// The section's place in the list it is written in, for whoever edits the configuration.
    public let configIndex: Int?
    /// The section's `type`. `grid` is the only one the frontend has.
    public let type: String
    /// How many of the view's columns the section takes.
    public let columnSpan: Int
    /// How many rows of the view's grid the section takes, where sections are placed densely.
    public let rowSpan: Int
    /// The panel the section is drawn on, when it asks for one.
    public let background: HADashboardSectionBackground?
    /// The theme the section is drawn in, in place of the view's.
    public let theme: String?
    public let cards: [HADashboardCard]
    /// Badges shown at the top of the section.
    public let badges: [HADashboardBadge]
    /// Sections laid out inside this one.
    public let sections: [HADashboardSection]
    public let visibility: [HADashboardCondition]
    /// A strategy can hand back a section it wants left out.
    public let isDisabled: Bool
    public let strategy: HADashboardStrategyReference?
    /// The whole configuration, for what the typed model does not carry.
    public let raw: HADashboardValue

    init(value: HADashboardValue, index: Int, configIndex: Int? = nil) {
        self.configIndex = configIndex
        self.raw = value
        self.type = value["type"]?.stringValue ?? "grid"
        self.columnSpan = max(1, value["column_span"]?.intValue ?? 1)
        self.rowSpan = max(1, value["row_span"]?.intValue ?? 1)
        self.background = HADashboardSectionBackground(value: value["background"])
        self.theme = value["theme"]?.stringValue
        var cards = HADashboardCard.list(from: value["cards"])
        // A `title` is the deprecated way to head a section; the frontend turns it into a heading.
        if let title = value["title"]?.stringValue, !title.isEmpty {
            cards.insert(HADashboardCard(value: ["type": "heading", "heading": .string(title)], index: -1), at: 0)
        }
        self.cards = cards
        self.badges = HADashboardBadge.list(from: value["badges"])
        self.sections = HADashboardSection.list(from: value["sections"])
        self.visibility = HADashboardCondition.list(from: value["visibility"])
        self.isDisabled = value["disabled"]?.boolValue ?? false
        self.strategy = HADashboardStrategyReference(value: value["strategy"])
        self.id = "\(index):\(cards.first?.id ?? type)"
    }

    /// Every card of the section, those of the sections inside it included.
    public var allCards: [HADashboardCard] {
        cards + sections.flatMap(\.allCards)
    }

    static func list(from value: HADashboardValue?) -> [HADashboardSection] {
        (value?.arrayValue ?? []).enumerated().map { index, section in
            HADashboardSection(value: section, index: index, configIndex: index)
        }
    }
}
