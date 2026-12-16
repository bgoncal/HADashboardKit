import Foundation

/// What a `sections` view shows above its sections: a card, and where the view's badges go.
public struct HADashboardViewHeader: Equatable, Sendable {
    public let card: HADashboardCard?
    public let layout: HADashboardViewHeaderLayout
    public let badgesPosition: HADashboardBadgesPosition
    public let badgesWrap: HADashboardBadgesWrap

    init(value: HADashboardValue) {
        self.card = value["card"].map { HADashboardCard(value: $0, index: 0) }
        self.layout = value["layout"]?.stringValue.map { HADashboardViewHeaderLayout(rawValue: $0) ?? .unknown }
            ?? .center
        self.badgesPosition = value["badges_position"]?.stringValue
            .map { HADashboardBadgesPosition(rawValue: $0) ?? .unknown } ?? .bottom
        self.badgesWrap = value["badges_wrap"]?.stringValue
            .map { HADashboardBadgesWrap(rawValue: $0) ?? .unknown } ?? .wrap
    }
}
