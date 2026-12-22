import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The pages and sheets of the dashboards slice in the states the snapshot tests draw them, on the
/// fixture host.
enum DashboardsSnapshotPage: String, CaseIterable {
    /// The dashboards' settings as an administrator sees them.
    case management
    /// A new dashboard's details, with what a map suggests.
    case detailNew = "detail-new"
    /// A user's dashboard being changed.
    case detailEdit = "detail-edit"
    /// A dashboard written in YAML, which is only told about.
    case detailYAML = "detail-yaml"
    /// A built-in panel being changed.
    case panelDetail = "panel-detail"
    /// What a new dashboard can start as.
    case newDashboard = "new-dashboard"
    case resources
    /// No resources at all.
    case resourcesEmpty = "resources-empty"
    case resourceNew = "resource-new"
    /// A deprecated resource being changed, which keeps its type on offer.
    case resourceEdit = "resource-edit"
    case takeControl = "take-control"
    case takeControlYAML = "take-control-yaml"
    /// A My link the frontend does not know.
    case myLinkNotSupported = "my-link-not-supported"
    /// A My link to a page of an integration that is not set up.
    case myLinkNoComponent = "my-link-no-component"

    @MainActor
    func view() -> some View {
        let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
        if self == .resourcesEmpty {
            host.dashboardsServer.resources = []
        }
        let dashboards = ManagedDashboard.items(
            dashboards: .array(host.dashboardsServer.dashboards),
            panels: .object(host.dashboardsServer.panels),
            defaultPanel: "home"
        )
        return content(host: host, dashboards: dashboards)
            .environmentObject(host.context)
    }

    // One arm a state.
    // swiftlint:disable:next cyclomatic_complexity
    @MainActor @ViewBuilder
    private func content(host: DashboardPanelsPreviewHost, dashboards: [ManagedDashboard]) -> some View {
        let rooms = dashboards.first { $0.urlPath == "lovelace-rooms" }
        let wall = dashboards.first { $0.urlPath == "wall-tablet" }
        let light = dashboards.first { $0.urlPath == "light" }
        switch self {
        case .management:
            NavigationStack {
                DashboardsManagementPage(host: host)
            }
        case .detailNew:
            DashboardDetailSheet(
                host: host,
                request: DashboardDetailRequest(option: .map, config: ["strategy": ["type": "map"]], mapTitle: "Map"),
                taken: ["map", "dashboard-map"],
                onDelete: { _ in },
                onChange: {}
            )
        case .detailEdit:
            if let rooms {
                DashboardDetailSheet(
                    host: host,
                    request: DashboardDetailRequest(dashboard: rooms),
                    taken: [],
                    onDelete: { _ in },
                    onChange: {}
                )
            }
        case .detailYAML:
            if let wall {
                DashboardDetailSheet(
                    host: host,
                    request: DashboardDetailRequest(dashboard: wall),
                    taken: [],
                    onDelete: { _ in },
                    onChange: {}
                )
            }
        case .panelDetail:
            if let light {
                DashboardPanelDetailSheet(host: host, dashboard: light, title: "Lights", onChange: {})
            }
        case .newDashboard:
            DashboardNewDashboardSheet(mapTitle: "Map") { _, _ in }
        case .resources, .resourcesEmpty:
            NavigationStack {
                DashboardResourcesPage(host: host)
            }
        case .resourceNew:
            DashboardResourceDetailSheet(host: host, resource: nil, onChange: {})
        case .resourceEdit:
            DashboardResourceDetailSheet(
                host: host,
                resource: DashboardResource(id: "c3", type: .js, url: "/local/legacy-card.js"),
                onChange: {}
            )
        case .takeControl:
            DashboardTakeControlSheet(host: host, urlPath: "map", generated: ["views": []])
        case .takeControlYAML:
            DashboardTakeControlSheet(host: host, urlPath: "wall-tablet", mode: .yaml, generated: ["views": []])
        case .myLinkNotSupported:
            NavigationStack {
                DashboardMyLinkPage(host: host, link: MyLink(key: "nope"))
            }
        case .myLinkNoComponent:
            NavigationStack {
                DashboardMyLinkPage(host: host, link: MyLink(key: "config_zha"))
            }
        }
    }
}
