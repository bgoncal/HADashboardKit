import Foundation

/// A dashboard as the dashboards' settings list it and act on it (`DataTableItem` of
/// `ha-config-lovelace-dashboards`): one of the built-in ones the server generates, or one a user
/// made.
public struct ManagedDashboard: Identifiable, Equatable, Sendable {
    /// The id the server changes and deletes it by; `nil` for a built-in dashboard.
    public var dashboardId: String?
    public var urlPath: String
    /// `nil` for a built-in dashboard the server gives no title: it is named by the frontend's
    /// words for its panel.
    public var title: String?
    /// As the server writes it: `mdi:view-dashboard`.
    public var icon: String?
    public var kind: ManagedDashboardKind
    public var mode: DashboardConfigMode
    /// The YAML file it is written in, for one that is.
    public var filename: String?
    public var requiresAdmin: Bool
    public var showsInSidebar: Bool
    /// Whether everyone opens on it.
    public var isDefault: Bool

    public var id: String {
        urlPath
    }

    public init(
        dashboardId: String? = nil,
        urlPath: String,
        title: String? = nil,
        icon: String? = nil,
        kind: ManagedDashboardKind = .userCreated,
        mode: DashboardConfigMode = .storage,
        filename: String? = nil,
        requiresAdmin: Bool = false,
        showsInSidebar: Bool = true,
        isDefault: Bool = false
    ) {
        self.dashboardId = dashboardId
        self.urlPath = urlPath
        self.title = title
        self.icon = icon
        self.kind = kind
        self.mode = mode
        self.filename = filename
        self.requiresAdmin = requiresAdmin
        self.showsInSidebar = showsInSidebar
        self.isDefault = isDefault
    }

    /// The panels whose dashboards are listed as built in, in the frontend's order
    /// (`PANEL_DASHBOARDS`).
    public static let builtInPanels = ["home", "light", "security", "climate", "energy", "maintenance"]
    /// The panel everyone opens on when nothing else is chosen (`DEFAULT_PANEL`).
    public static let defaultPanel = "home"
    /// The built-in dashboard whose "edit" is its own configuration page.
    public static let energyPanel = "energy"

    /// The dashboard everyone opens on, from what the frontend keeps for everyone under `core`.
    public static func defaultPanel(systemData: HADashboardValue?) -> String {
        systemData?["default_panel"]?.stringValue.flatMap { $0.isEmpty ? nil : $0 } ?? defaultPanel
    }

    /// The list the page shows (`_getItems`): the built-in dashboards the server has, then the
    /// users' by title.
    public static func items(
        dashboards: HADashboardValue?,
        panels: HADashboardValue?,
        defaultPanel: String
    ) -> [ManagedDashboard] {
        let builtIn = builtInPanels.compactMap { urlPath -> ManagedDashboard? in
            guard let panel = panels?[urlPath] else {
                return nil
            }
            return ManagedDashboard(
                urlPath: urlPath,
                title: panel["title"]?.stringValue,
                icon: panel["icon"]?.stringValue,
                kind: .builtIn,
                requiresAdmin: panel["require_admin"]?.boolValue ?? false,
                showsInSidebar: panel["show_in_sidebar"]?.boolValue ?? false,
                isDefault: urlPath == defaultPanel
            )
        }
        let users = (dashboards?.arrayValue ?? []).compactMap { dashboard -> ManagedDashboard? in
            guard let urlPath = dashboard["url_path"]?.stringValue else {
                return nil
            }
            return ManagedDashboard(
                dashboardId: dashboard["id"]?.stringValue,
                urlPath: urlPath,
                title: dashboard["title"]?.stringValue ?? urlPath,
                icon: dashboard["icon"]?.stringValue,
                mode: DashboardConfigMode(serverValue: dashboard["mode"]?.stringValue),
                filename: dashboard["filename"]?.stringValue,
                requiresAdmin: dashboard["require_admin"]?.boolValue ?? false,
                showsInSidebar: dashboard["show_in_sidebar"]?.boolValue ?? false,
                isDefault: urlPath == defaultPanel
            )
        }
        .sorted { ($0.title ?? "").localizedStandardCompare($1.title ?? "") == .orderedAscending }
        return builtIn + users
    }

    /// The addresses a new dashboard cannot take (`_collectTakenDashboardUrlPaths`): the users'
    /// dashboards, every panel, and the old overview's.
    public static func takenURLPaths(dashboards: [ManagedDashboard], panels: HADashboardValue?) -> Set<String> {
        var taken = Set(dashboards.map(\.urlPath))
        taken.formUnion(panels?.objectValue?.keys.map { $0 } ?? [])
        taken.insert("lovelace")
        return taken
    }

    /// What the row's menu offers, in the frontend's order.
    public var actions: [ManagedDashboardAction] {
        var actions: [ManagedDashboardAction] = [.setAsDefault]
        switch kind {
        case .builtIn:
            actions.append(.editPanel)
        case .userCreated where mode == .storage:
            actions += [.edit, .duplicate, .delete]
        case .userCreated:
            break
        }
        return actions
    }
}
