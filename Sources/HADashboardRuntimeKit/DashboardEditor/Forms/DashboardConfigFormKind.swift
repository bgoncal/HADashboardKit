/// What a visual editor edits: each kind has its own table of types, and its own way of writing one
/// that is nothing but an entity.
public enum DashboardConfigFormKind: String, CaseIterable, Sendable {
    case card
    case badge
    /// A row of an entities card.
    case row
    /// A control under a tile, an area or a thermostat.
    case feature
    /// A badge beside a heading.
    case headingBadge = "heading_badge"
    /// What an entities card draws over or under its rows.
    case headerFooter = "header_footer"
    /// An element placed on a picture-elements card.
    case element
    /// The entities of the cards that list some, each with the settings its card knows.
    case historyEntity = "history_entity"
    case statisticEntity = "statistic_entity"
    case distributionEntity = "distribution_entity"
    case glanceEntity = "glance_entity"
    case pictureGlanceEntity = "picture_glance_entity"
    case mapEntity = "map_entity"
    /// A condition that shows or hides something, or that picks a map's entities.
    case condition
    /// A section of a view, and the strategy that fills one.
    case section
    case sectionStrategy = "section_strategy"
    /// A view, and how what is over and under its sections is laid out.
    case view
    case viewHeader = "view_header"
    case viewFooter = "view_footer"

    /// Whether an item may be written as just its entity's id.
    public var allowsBareEntity: Bool {
        switch self {
        case .card, .badge, .feature, .headerFooter, .element, .condition, .section, .sectionStrategy, .view,
             .viewHeader, .viewFooter: false
        default: true
        }
    }

    /// The key an item written as just its entity is kept under once it says more.
    public var bareKey: String {
        "entity"
    }

    /// Whether an item says what it is in its `type`, and is nothing without one.
    public var requiresType: Bool {
        switch self {
        case .card, .feature, .headerFooter, .element, .sectionStrategy: true
        default: false
        }
    }
}
