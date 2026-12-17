import Foundation

/// A tile: the frontend's `TileCardConfig`.
///
/// The deprecated `name`, `hide_state` and `state_content` options are read into `primary` and
/// `secondary`, so a renderer only has those two to look at.
public struct HADashboardTileCard: Equatable, Sendable {
    public let entity: String
    /// The first line. `nil` is the entity's name.
    public let primary: HADashboardEntityContent?
    /// The second line. `nil` is the entity's state, in the way its domain usually reads.
    public let secondary: HADashboardEntityContent?
    public let icon: String?
    public let color: String?
    public let showsEntityPicture: Bool
    public let isVertical: Bool
    public let features: [HADashboardCardFeature]
    public let featuresPosition: HADashboardCardFeaturePosition
    public let tapAction: HADashboardAction?
    public let holdAction: HADashboardAction?
    public let doubleTapAction: HADashboardAction?
    public let iconTapAction: HADashboardAction?
    public let iconHoldAction: HADashboardAction?
    public let iconDoubleTapAction: HADashboardAction?
    /// How the state is written when it is a moment in time.
    public let timeFormat: HADashboardTimestampFormat?

    public init(
        entity: String,
        primary: HADashboardEntityContent? = nil,
        secondary: HADashboardEntityContent? = nil,
        icon: String? = nil,
        color: String? = nil,
        showsEntityPicture: Bool = false,
        isVertical: Bool = false,
        features: [HADashboardCardFeature] = [],
        featuresPosition: HADashboardCardFeaturePosition = .bottom,
        tapAction: HADashboardAction? = nil,
        holdAction: HADashboardAction? = nil,
        doubleTapAction: HADashboardAction? = nil,
        iconTapAction: HADashboardAction? = nil,
        iconHoldAction: HADashboardAction? = nil,
        iconDoubleTapAction: HADashboardAction? = nil,
        timeFormat: HADashboardTimestampFormat? = nil
    ) {
        self.entity = entity
        self.primary = primary
        self.secondary = secondary
        self.icon = icon
        self.color = color
        self.showsEntityPicture = showsEntityPicture
        self.isVertical = isVertical
        self.features = features
        self.featuresPosition = featuresPosition
        self.tapAction = tapAction
        self.holdAction = holdAction
        self.doubleTapAction = doubleTapAction
        self.iconTapAction = iconTapAction
        self.iconHoldAction = iconHoldAction
        self.iconDoubleTapAction = iconDoubleTapAction
        self.timeFormat = timeFormat
    }

    public init?(value: HADashboardValue) {
        guard let entity = value["entity"]?.stringValue else {
            return nil
        }
        self.entity = entity
        self
            .primary = HADashboardEntityContent(value: value["primary"]) ??
            HADashboardEntityContent(name: value["name"])
        if let secondary = HADashboardEntityContent(value: value["secondary"]) {
            self.secondary = secondary
        } else if value["hide_state"]?.boolValue == true {
            self.secondary = .hidden
        } else {
            self.secondary = HADashboardEntityContent(stateContent: value["state_content"])
        }
        self.icon = value["icon"]?.stringValue
        self.color = value["color"]?.stringValue
        self.showsEntityPicture = value["show_entity_picture"]?.boolValue ?? false
        self.isVertical = value["vertical"]?.boolValue ?? false
        self.features = HADashboardCardFeature.list(from: value["features"])
        self.featuresPosition = value["features_position"]?.stringValue
            .map { HADashboardCardFeaturePosition(rawValue: $0) ?? .unknown } ?? .bottom
        self.tapAction = HADashboardAction(value: value["tap_action"])
        self.holdAction = HADashboardAction(value: value["hold_action"])
        self.doubleTapAction = HADashboardAction(value: value["double_tap_action"])
        self.iconTapAction = HADashboardAction(value: value["icon_tap_action"])
        self.iconHoldAction = HADashboardAction(value: value["icon_hold_action"])
        self.iconDoubleTapAction = HADashboardAction(value: value["icon_double_tap_action"])
        self.timeFormat = HADashboardTimestampFormat(value: value["time_format"])
    }
}
