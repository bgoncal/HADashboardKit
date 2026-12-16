import Foundation

/// A section heading: the frontend's `HeadingCardConfig`.
public struct HADashboardHeadingCard: Equatable, Sendable {
    public let heading: String?
    public let style: HADashboardHeadingStyle
    public let icon: String?
    public let tapAction: HADashboardAction?
    public let badges: [HADashboardHeadingBadge]

    public init(value: HADashboardValue) {
        self.heading = value["heading"]?.stringValue
        self.style = value["heading_style"]?.stringValue.map { HADashboardHeadingStyle(rawValue: $0) ?? .unknown }
            ?? .title
        self.icon = value["icon"]?.stringValue
        self.tapAction = HADashboardAction(value: value["tap_action"])
        // `entities` is the deprecated name for `badges`.
        self.badges = ((value["badges"] ?? value["entities"])?.arrayValue ?? []).enumerated().map { index, badge in
            HADashboardHeadingBadge(value: badge, index: index)
        }
    }
}
