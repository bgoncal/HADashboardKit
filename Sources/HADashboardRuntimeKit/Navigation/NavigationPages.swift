import Foundation
import HADashboardKit
import HADashboardStrategiesKit

/// The pages of the server a link can lead to: what the one at an address is called and drawn
/// with (`compute-navigation-path-info.ts`), and all of those the frontend offers to pick from
/// (`ha-navigation-picker`).
public struct NavigationPages {
    private let panels: [String: HADashboardValue]
    private let areas: [DashboardArea]
    private let devices: [String: DashboardDevice]
    private let strings: NavigationPageStrings

    /// - Parameter panels: The server's panels (`get_panels`), by their address.
    public init(
        panels: HADashboardValue?,
        areas: [DashboardArea] = [],
        devices: [String: DashboardDevice] = [:],
        strings: NavigationPageStrings = NavigationPageStrings()
    ) {
        self.panels = panels?.objectValue ?? [:]
        self.areas = areas
        self.devices = devices
        self.strings = strings
    }

    /// The addresses of the dashboards whose configurations name their views.
    public var dashboardPaths: [String] {
        panels.filter { Self.isLovelace($0.value) }.keys.sorted()
    }

    /// The dashboard whose configuration is needed to name the page at an address, which is one of
    /// its views. `nil` for every other page.
    public func dashboardPath(namingViewAt path: String) -> String? {
        let segments = Self.segments(of: path)
        guard segments.count > 1, !segments[1].isEmpty, !segments[1].hasPrefix(Self.areaViewPrefix),
              let panel = panels[segments[0]], Self.isLovelace(panel) else {
            return nil
        }
        return segments[0]
    }

    /// What the page at an address is called and drawn with. A page the server does not have is
    /// called by the first part of its address.
    ///
    /// - Parameter configuration: The configuration of the dashboard the address is a view of
    ///   (``dashboardPath(namingViewAt:)``), once it is known.
    public func info(for path: String, configuration: HADashboardValue? = nil) -> NavigationPageInfo {
        let segments = Self.segments(of: path)
        let panelPath = segments.first ?? ""
        let subpath = segments.count > 1 ? segments[1] : ""
        if panelPath == "config", segments.count > 3, !segments[3].isEmpty {
            if subpath == "areas", segments[2] == "area" {
                return areaInfo(segments[3])
            }
            if subpath == "devices", segments[2] == "device" {
                return NavigationPageInfo(
                    label: devices[segments[3]]?.displayName ?? segments[3],
                    icon: NavigationConfigRoute.devices.icon
                )
            }
        }
        if panelPath == Self.appPanel, !subpath.isEmpty {
            return appInfo(subpath)
        }
        if panelPath == "config", let route = NavigationConfigRoute(rawValue: subpath) {
            return NavigationPageInfo(label: strings.routeTitles[route] ?? subpath, icon: route.icon)
        }
        if subpath.hasPrefix(Self.areaViewPrefix) {
            return areaInfo(String(subpath.dropFirst(Self.areaViewPrefix.count)))
        }
        let panelInfo = panelInfo(panelPath)
        for (index, view) in (configuration?["views"]?.arrayValue ?? []).enumerated()
            where !subpath.isEmpty && Self.viewPath(view, index: index) == subpath {
            return NavigationPageInfo(
                label: Self.viewTitle(view, index: index),
                icon: view["icon"]?.stringValue ?? Self.viewIcon
            )
        }
        return panelInfo
    }

    /// The pages offered to pick from, under the headings and in the order the frontend lists
    /// them: the dashboards, the views of the user's own, the apps with a page, and the rest.
    ///
    /// - Parameters:
    ///   - configurations: The configurations of the dashboards at ``dashboardPaths``, by their
    ///     address; one without views is one the frontend generates.
    ///   - appPanels: The pages of the apps (the Supervisor's `/ingress/panels`), by their slug.
    public func targets(
        configurations: [String: HADashboardValue] = [:],
        appPanels: HADashboardValue? = nil
    ) -> [HomeNavigationTarget] {
        var targets: [HomeNavigationTarget] = []
        for (panelPath, panel) in panels where !Self.systemPanels.contains(panelPath)
            && panel["component_name"]?.stringValue != Self.appPanel {
            let isDashboard = Self.isLovelace(panel) || Self.panelDashboards.contains(panelPath)
            targets.append(HomeNavigationTarget(
                path: "/\(panelPath)",
                label: panelInfo(panelPath).label,
                icon: Self.panelIcon(panel) ?? Self.dashboardIcon,
                group: isDashboard ? .dashboards : .otherRoutes
            ))
            for (index, view) in (configurations[panelPath]?["views"]?.arrayValue ?? []).enumerated() {
                targets.append(HomeNavigationTarget(
                    path: "/\(panelPath)/\(Self.viewPath(view, index: index))",
                    label: Self.viewTitle(view, index: index),
                    icon: view["icon"]?.stringValue ?? Self.viewIcon,
                    group: .views
                ))
            }
        }
        targets += (appPanels?.objectValue ?? [:]).map { slug, panel in
            HomeNavigationTarget(
                path: "/\(Self.appPanel)/\(slug)",
                label: Self.nonempty(panel["title"]) ?? slug,
                icon: Self.nonempty(panel["icon"]) ?? Self.appIcon,
                group: .apps
            )
        }
        targets += NavigationConfigRoute.allCases.map { route in
            HomeNavigationTarget(
                path: "/config/\(route.rawValue)",
                label: strings.routeTitles[route] ?? route.rawValue,
                icon: route.icon,
                group: .otherRoutes
            )
        }
        return NavigationPageGroup.allCases.flatMap { group in
            targets.filter { $0.group == group }.sorted(by: Self.isListedBefore)
        }
    }

    // MARK: - The parts

    /// The prefix of the home's views of areas.
    private static let areaViewPrefix = "areas-"
    private static let appPanel = "app"
    private static let profilePanel = "profile"
    private static let marketplacePanel = "marketplace"
    /// A name of its own, which no language translates (`MARKETPLACE_NAME`).
    private static let marketplaceName = "Marketplace"
    private static let appIcon = "mdi:puzzle"
    private static let linkIcon = "mdi:link"
    private static let dashboardIcon = "mdi:view-dashboard"
    private static let viewIcon = "mdi:view-compact"
    /// The panels nobody opens by themselves (`SYSTEM_PANELS`).
    private static let systemPanels = ["_my_redirect", "notfound", appPanel]
    /// The built-in panels listed among the dashboards (`PANEL_DASHBOARDS`).
    private static let panelDashboards = ["home", "light", "security", "climate", "energy", "maintenance"]

    private static func segments(of path: String) -> [String] {
        let relative = path.hasPrefix("/") ? path.dropFirst() : path[...]
        return relative.split(omittingEmptySubsequences: false) { $0 == "/" || $0 == "?" }.map(String.init)
    }

    private static func isLovelace(_ panel: HADashboardValue) -> Bool {
        panel["component_name"]?.stringValue == "lovelace"
    }

    private static func nonempty(_ value: HADashboardValue?) -> String? {
        guard let text = value?.stringValue, !text.isEmpty else {
            return nil
        }
        return text
    }

    private func panelInfo(_ panelPath: String) -> NavigationPageInfo {
        guard let panel = panels[panelPath] else {
            return NavigationPageInfo(label: panelPath, icon: Self.linkIcon)
        }
        let title = panelPath == Self.profilePanel ? panelPath : Self.nonempty(panel["title"])
        let label = panelPath == Self.marketplacePanel
            ? Self.marketplaceName
            : title.map { strings.panelTitle(for: $0) ?? $0 }
        return NavigationPageInfo(
            label: label ?? panelPath,
            icon: Self.panelIcon(panel) ?? (Self.isLovelace(panel) ? Self.dashboardIcon : Self.linkIcon)
        )
    }

    /// `getPanelIcon`.
    private static func panelIcon(_ panel: HADashboardValue) -> String? {
        nonempty(panel["icon"]) ?? (panel["component_name"]?.stringValue == profilePanel ? "mdi:account" : nil)
    }

    private func areaInfo(_ areaId: String) -> NavigationPageInfo {
        let area = areas.first { $0.areaId == areaId }
        return NavigationPageInfo(label: area?.name ?? areaId, icon: area?.icon ?? "mdi:texture-box")
    }

    /// An app's page, called as its panel in the sidebar is.
    private func appInfo(_ slug: String) -> NavigationPageInfo {
        let panel = panels.values.first { panel in
            panel["component_name"]?.stringValue == Self.appPanel
                && (panel["config"]?["ingress"] ?? panel["config"]?["addon"])?.stringValue == slug
        }
        return NavigationPageInfo(
            label: Self.nonempty(panel?["title"]) ?? slug,
            icon: Self.nonempty(panel?["icon"]) ?? Self.appIcon
        )
    }

    private static func viewPath(_ view: HADashboardValue, index: Int) -> String {
        view["path"]?.stringValue ?? String(index)
    }

    /// `computeViewTitle`: its title, or its address in words, or its place.
    private static func viewTitle(_ view: HADashboardValue, index: Int) -> String {
        if let title = view["title"]?.stringValue {
            return title
        }
        guard let path = nonempty(view["path"]) else {
            return String(index)
        }
        return path
            .split(separator: "_")
            .map { $0.prefix(1).uppercased() + $0.dropFirst() }
            .joined(separator: " ")
    }

    /// By name whatever the case, the pages called by their address last.
    private static func isListedBefore(_ first: HomeNavigationTarget, _ second: HomeNavigationTarget) -> Bool {
        let isAddress = (first.label.hasPrefix("/"), second.label.hasPrefix("/"))
        if isAddress.0 != isAddress.1 {
            return isAddress.1
        }
        let order = first.label.localizedCaseInsensitiveCompare(second.label)
        return order == .orderedSame ? first.path < second.path : order == .orderedAscending
    }
}
