import Foundation

/// A view of a dashboard: the frontend's `LovelaceViewConfig`.
public struct HADashboardView: Equatable, Sendable, Identifiable {
    /// The view's `path`, or its index when it has none. What a `navigate` action names.
    public let id: String
    public let type: HADashboardViewType
    public let title: String?
    public let path: String?
    public let icon: String?
    /// Shows the title beside the icon on the view's tab, where a view with an icon shows the
    /// icon alone.
    public let showsIconAndTitle: Bool
    /// The theme the view is drawn in, in place of the dashboard's.
    public let theme: String?
    /// What is behind the view, in place of the dashboard's background.
    public let background: HADashboardBackground?
    /// Who sees the view among the dashboard's tabs.
    public let visibility: HADashboardViewVisibility
    /// The old way of asking for a `panel` view: `panel: true`. ``type`` already says so.
    public let isPanel: Bool
    /// Lets a `sections` view fill the gaps a wide section leaves with the sections after it.
    public let placesSectionsDensely: Bool
    /// Leaves room over a `sections` view's content, for a picture behind it to show.
    public let hasTopMargin: Bool
    /// A subview is reached from another view and shows a back button instead of the view tabs.
    public let isSubview: Bool
    public let backPath: String?
    /// The most columns of sections a `sections` view lays out side by side.
    public let maxColumns: Int
    public let sections: [HADashboardSection]
    public let cards: [HADashboardCard]
    public let badges: [HADashboardBadge]
    public let header: HADashboardViewHeader?
    public let footer: HADashboardViewFooter?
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
        self.showsIconAndTitle = value["show_icon_and_title"]?.boolValue ?? false
        self.theme = value["theme"]?.stringValue
        self.background = HADashboardBackground(value: value["background"])
        self.visibility = HADashboardViewVisibility(value: value["visible"])
        self.isPanel = value["panel"]?.boolValue ?? false
        self.placesSectionsDensely = value["dense_section_placement"]?.boolValue ?? false
        self.hasTopMargin = value["top_margin"]?.boolValue ?? false
        self.isSubview = value["subview"]?.boolValue ?? false
        self.backPath = value["back_path"]?.stringValue
        self.maxColumns = value["max_columns"]?.intValue ?? Self.defaultMaxColumns
        self.sections = HADashboardSection.list(from: value["sections"])
        self.cards = HADashboardCard.list(from: value["cards"])
        self.badges = (value["badges"]?.arrayValue ?? []).enumerated().map { index, badge in
            HADashboardBadge(value: badge, index: index)
        }
        self.header = value["header"].map(HADashboardViewHeader.init(value:))
        self.footer = value["footer"].map(HADashboardViewFooter.init(value:))
        self.sidebar = value["sidebar"].map(HADashboardViewSidebar.init(value:))
        self.strategy = HADashboardStrategyReference(value: value["strategy"])
    }
}
