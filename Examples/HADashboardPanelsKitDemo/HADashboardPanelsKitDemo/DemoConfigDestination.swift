import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Where the demo's settings rows lead: the kit's own settings pages, by their addresses.
enum DemoConfigDestination {
    @MainActor
    static func make(host: DashboardPanelsPreviewHost) -> DashboardConfigDestination {
        DashboardConfigDestination { path in
            let page: AnyView? = switch path {
            case "/config/general": AnyView(DashboardGeneralPage(host: host))
            case "/config/updates": AnyView(DashboardUpdatesPage(host: host))
            case "/config/repairs": AnyView(DashboardRepairsPage(host: host))
            case "/config/logs": AnyView(DashboardLogsPage(host: host))
            case "/config/backup": AnyView(DashboardBackupsPage(host: host))
            case "/config/analytics": AnyView(DashboardAnalyticsPage(host: host))
            case "/config/network": AnyView(DashboardNetworkPage(host: host))
            case "/config/storage": AnyView(DashboardStoragePage(host: host))
            case "/config/hardware": AnyView(DashboardHardwarePage(host: host))
            case "/config/info": AnyView(DashboardAboutPage(host: host, appVersion: "Demo"))
            case "/config/tools/yaml": AnyView(DashboardYAMLToolPage(host: host))
            case "/config/tools/assist": AnyView(DashboardAssistToolPage(host: host))
            case "/config/tools/state": AnyView(DashboardStatesToolPage(host: host))
            case "/config/tools/action": AnyView(DashboardActionsToolPage(host: host))
            case "/config/tools/template": AnyView(DashboardTemplateToolPage(host: host))
            case "/config/tools/event": AnyView(DashboardEventsToolPage(host: host))
            case "/config/tools/statistics": AnyView(DashboardStatisticsToolPage(host: host))
            default: nil
            }
            return page.map { AnyView($0.environmentObject(host.context)) }
        }
    }
}
