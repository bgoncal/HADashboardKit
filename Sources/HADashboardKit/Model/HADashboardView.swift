import Foundation

/// A view of a dashboard: the frontend's `LovelaceViewConfig`.
public struct HADashboardView: Equatable, Sendable, Identifiable {
    /// The view's `path`, or its index when it has none. What a `navigate` action names.
    public let id: String
    public let type: HADashboardViewType
    public let title: String?
    public let path: String?
    public let icon: String?
    /// A subview is reached from another view and shows a back button instead of the view tabs.
    public let isSubview: Bool
    public let backPath: String?
    /// The most columns of sections a `sections` view lays out side by side.
    public let maxColumns: Int
    public let sections: [HADashboardSection]
    public let cards: [HADashboardCard]
    public let badges: [HADashboardBadge]
    public let header: HADashboardViewHeader?
    public let sidebar: HADashboardViewSidebar?
    /// Set when the view's content is generated when it is opened, as every view of the home
    /// dashboard is. Its sections and cards are empty until a strategy resolves it.
    public let strategy: HADashboardStrategyReference?
    /// The whole configuration, for what the typed model does not carry.
    public let raw: HADashboardValue

    /// The frontend's default for `max_columns`.
    public static let defaultMaxColumns = 4

    init(value: HADashboardValue, index: Int) {
        self.raw = value
        self.path = value["path"]?.stringValue
        self.id = path ?? String(index)
        self.type = HADashboardViewType(value: value)
        self.title = value["title"]?.stringValue
        self.icon = value["icon"]?.stringValue
        self.isSubview = value["subview"]?.boolValue ?? false
        self.backPath = value["back_path"]?.stringValue
        self.maxColumns = value["max_columns"]?.intValue ?? Self.defaultMaxColumns
        self.sections = HADashboardSection.list(from: value["sections"])
        self.cards = HADashboardCard.list(from: value["cards"])
        self.badges = (value["badges"]?.arrayValue ?? []).enumerated().map { index, badge in
            HADashboardBadge(value: badge, index: index)
        }
        self.header = value["header"].map(HADashboardViewHeader.init(value:))
        self.sidebar = value["sidebar"].map(HADashboardViewSidebar.init(value:))
        self.strategy = HADashboardStrategyReference(value: value["strategy"])
    }
}
