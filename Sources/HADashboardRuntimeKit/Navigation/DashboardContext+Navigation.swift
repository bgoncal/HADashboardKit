import Foundation
import HADashboardKit

extension DashboardContext {
    /// The pages of the server a link can lead to.
    public var navigationPages: NavigationPages {
        NavigationPages(panels: panels, areas: hass.areas, devices: hass.devices, strings: strings.navigation)
    }

    /// What a shortcut with no words or icon of its own is called and drawn with, by what it does:
    /// the frontend's `getShortcutCardDefaults`.
    public func shortcutDefaults(for action: HADashboardAction?) -> NavigationPageInfo {
        switch action?.unconfirmed {
        case let .navigate(path, _):
            let pages = navigationPages
            let dashboard = pages.dashboardPath(namingViewAt: path)
            return pages.info(for: path, configuration: dashboard.flatMap { dashboardConfigurations[$0] })
        case .assist:
            return NavigationPageInfo(label: strings.navigation.assist, icon: "mdi:microphone")
        case let .url(path):
            return NavigationPageInfo(label: path, icon: "mdi:open-in-new")
        case let .performAction(call):
            return NavigationPageInfo(label: "\(call.domain).\(call.service)", icon: "mdi:room-service")
        case nil, .some(.none), .moreInfo, .toggle, .fireDomEvent, .confirmed, .unknown:
            return NavigationPageInfo(label: "", icon: "mdi:link")
        }
    }

    /// Reads the configuration a shortcut's view is named in, for a shortcut that leads to one and
    /// has to borrow its name or icon.
    public func loadShortcutDefaults(for action: HADashboardAction?) async {
        guard case let .navigate(path, _) = action?.unconfirmed,
              let dashboard = navigationPages.dashboardPath(namingViewAt: path),
              let configuration = await loadDashboardConfiguration(dashboard),
              dashboardConfigurations[dashboard] != configuration else {
            return
        }
        dashboardConfigurations[dashboard] = configuration
    }
}
