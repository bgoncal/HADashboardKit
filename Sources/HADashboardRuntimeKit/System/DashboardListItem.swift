import Foundation

/// A dashboard as the dashboards' settings list it (`ha-config-lovelace-dashboards`' row): one of
/// the built-in ones the server generates, or one a user made.
public struct DashboardListItem: Identifiable, Equatable, Sendable {
    public var urlPath: String
    /// `nil` for a built-in dashboard, which is named by the frontend's words for its panel.
    public var title: String?
    /// As the server writes it: `mdi:view-dashboard`.
    public var icon: String?
    public var isBuiltIn: Bool
    /// Whether it was written in YAML rather than in the dashboards' editor.
    public var isYAML: Bool
    public var requiresAdmin: Bool
    public var showsInSidebar: Bool

    public var id: String {
        urlPath
    }

    public init(
        urlPath: String,
        title: String? = nil,
        icon: String? = nil,
        isBuiltIn: Bool = false,
        isYAML: Bool = false,
        requiresAdmin: Bool = false,
        showsInSidebar: Bool = true
    ) {
        self.urlPath = urlPath
        self.title = title
        self.icon = icon
        self.isBuiltIn = isBuiltIn
        self.isYAML = isYAML
        self.requiresAdmin = requiresAdmin
        self.showsInSidebar = showsInSidebar
    }

    /// The panels whose dashboards are listed as built in, in the frontend's order
    /// (`PANEL_DASHBOARDS`).
    public static let builtInPanels = ["home", "light", "security", "climate", "energy", "maintenance"]

    /// The list the page shows (`_getItems`): the built-in dashboards the server has, then the
    /// users' by title.
    public static func items(dashboards: HADashboardValue?, panels: HADashboardValue?) -> [DashboardListItem] {
        let builtIn = builtInPanels.compactMap { urlPath -> DashboardListItem? in
            guard let panel = panels?[urlPath] else {
                return nil
            }
            return DashboardListItem(
                urlPath: urlPath,
                title: panel["title"]?.stringValue,
                icon: panel["icon"]?.stringValue,
                isBuiltIn: true,
                requiresAdmin: panel["require_admin"]?.boolValue ?? false,
                showsInSidebar: panel["show_in_sidebar"]?.boolValue ?? false
            )
        }
        let users = (dashboards?.arrayValue ?? []).compactMap { dashboard -> DashboardListItem? in
            guard let urlPath = dashboard["url_path"]?.stringValue else {
                return nil
            }
            return DashboardListItem(
                urlPath: urlPath,
                title: dashboard["title"]?.stringValue ?? urlPath,
                icon: dashboard["icon"]?.stringValue,
                isYAML: dashboard["mode"]?.stringValue == "yaml",
                requiresAdmin: dashboard["require_admin"]?.boolValue ?? false,
                showsInSidebar: dashboard["show_in_sidebar"]?.boolValue ?? false
            )
        }
        .sorted { ($0.title ?? "").localizedStandardCompare($1.title ?? "") == .orderedAscending }
        return builtIn + users
    }
}
