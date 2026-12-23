#if os(tvOS)
/// What a tile about one entity is configured with, whichever type of card it comes from: on a
/// television the cards that show one entity's state all become a tile, and the rest of what they
/// offer is in the entity's details.
struct TVEntityTile {
    let entity: String
    var name: HADashboardEntityContent?
    /// What the second line says. `nil` for what the entity's domain says by default.
    var state: HADashboardEntityContent?
    var icon: String?
    var color: String?
    var showsPicture = false
    var tapAction: HADashboardAction?
    var iconTapAction: HADashboardAction?
    var holdAction: HADashboardAction?

    init(
        entity: String,
        name: HADashboardEntityContent? = nil,
        state: HADashboardEntityContent? = nil,
        icon: String? = nil,
        color: String? = nil,
        tapAction: HADashboardAction? = nil,
        holdAction: HADashboardAction? = nil
    ) {
        self.entity = entity
        self.name = name
        self.state = state
        self.icon = icon
        self.color = color
        self.tapAction = tapAction
        self.holdAction = holdAction
    }

    init(_ card: HADashboardTileCard) {
        self.init(
            entity: card.entity,
            name: card.primary,
            state: card.secondary,
            icon: card.icon,
            color: card.color,
            tapAction: card.tapAction,
            holdAction: card.holdAction
        )
        self.iconTapAction = card.iconTapAction
        self.showsPicture = card.showsEntityPicture
    }

    init(_ card: HADashboardButtonCard, entity: String) {
        self.init(
            entity: entity,
            name: card.name,
            icon: card.icon,
            color: card.color,
            tapAction: card.tapAction,
            holdAction: card.holdAction
        )
    }

    init(_ card: HADashboardEntityCard) {
        self.init(
            entity: card.entity,
            name: card.name,
            state: card.attribute.map { .parts([.attribute($0)]) },
            icon: card.icon,
            color: card.color,
            tapAction: card.tapAction,
            holdAction: card.holdAction
        )
    }

    init(_ card: HADashboardSensorCard) {
        self.init(entity: card.entity, name: card.name, icon: card.icon, color: card.color)
    }

    init(_ card: HADashboardLightCard) {
        self.init(
            entity: card.entity,
            name: card.name,
            icon: card.icon,
            tapAction: card.tapAction,
            holdAction: card.holdAction
        )
    }

    init(_ card: HADashboardGaugeCard) {
        self.init(
            entity: card.entity,
            name: card.name,
            state: card.attribute.map { .parts([.attribute($0)]) },
            color: card.color,
            tapAction: card.tapAction,
            holdAction: card.holdAction
        )
    }

    init(_ card: HADashboardWeatherForecastCard) {
        self.init(
            entity: card.entity,
            name: card.name,
            state: .parts([.state(variant: nil), .attribute("temperature")]),
            tapAction: card.tapAction,
            holdAction: card.holdAction
        )
    }

    init(_ row: HADashboardEntityRow) {
        self.init(
            entity: row.entity,
            name: row.name,
            icon: row.icon,
            color: row.color,
            tapAction: row.tapAction,
            holdAction: row.holdAction
        )
        // The type of row that shows a state and has no switch for it.
        if row.type == Self.rowWithoutToggle {
            self.iconTapAction = HADashboardAction.none
        }
    }

    private static let rowWithoutToggle = "simple-entity"

    /// What selecting the tile does.
    ///
    /// A tile has two places to tap in the browser: its icon, which acts, and the rest, which opens
    /// the details. The remote has one button, so selecting acts where there is something to do at
    /// once, and holding it brings up a menu with the details.
    func selectAction(domain: Domain?) -> HADashboardAction {
        if let tapAction, tapAction.isActionable, !tapAction.opensDetails {
            return tapAction
        }
        if let iconTapAction {
            return iconTapAction.isActionable ? iconTapAction : .moreInfo(entityId: nil)
        }
        return domain?.actsWhenSelected == true ? .toggle : .moreInfo(entityId: nil)
    }

    /// What the menu of a held tile offers beside the entity's details: the action the configuration
    /// gives to holding it, when that is another one.
    var menuAction: HADashboardAction? {
        holdAction.flatMap { $0.isActionable && !$0.opensDetails ? $0 : nil }
    }
}
#endif
