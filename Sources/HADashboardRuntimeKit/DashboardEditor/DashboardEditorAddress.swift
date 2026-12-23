import HADashboardKit

/// The addresses of the dashboards the editor knows. The overview is `nil` to the server's commands and
/// `lovelace` in its events and its panels.
public enum DashboardEditorAddress {
    /// What the overview is called where it has a name.
    public static let overview = "lovelace"

    public static func name(of urlPath: String?) -> String {
        urlPath ?? overview
    }

    /// The address the server's commands take.
    public static func urlPath(of name: String) -> String? {
        name == overview ? nil : name
    }

    /// Whether a `lovelace_updated` event is about a dashboard.
    public static func isAbout(_ event: HADashboardValue, urlPath: String?) -> Bool {
        name(of: event["data"]?["url_path"]?.stringValue) == name(of: urlPath)
    }

    /// How the server keeps a dashboard, from its panels (`get_panels`). One that is not among them is
    /// taken to be kept by the server, which refuses to save it if it is not.
    public static func mode(of urlPath: String?, panels: HADashboardValue?) -> DashboardConfigMode {
        let mode = panels?[name(of: urlPath)]?["config"]?["mode"]?.stringValue
        return DashboardConfigMode(serverValue: mode) == .yaml ? .yaml : .storage
    }

    /// The dashboards a card can be moved to: the ones the server keeps, the overview first.
    public static func choices(
        dashboards: HADashboardValue?,
        panels: HADashboardValue?,
        overview title: String
    ) -> [(address: String, title: String)] {
        let users = ManagedDashboard.items(dashboards: dashboards, panels: nil, defaultPanel: "")
            .filter { $0.mode == .storage }
            .map { (address: $0.urlPath, title: $0.title ?? $0.urlPath) }
        let isKept = panels?[overview]?["config"]?["mode"]?.stringValue == DashboardConfigMode.storage.rawValue
        guard isKept, !users.contains(where: { $0.address == overview }) else {
            return users
        }
        return [(address: overview, title: title)] + users
    }
}
