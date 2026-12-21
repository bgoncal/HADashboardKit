import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Each of the settings' pages about the home's registries the snapshot tests draw, on the
/// fixture host over ``DashboardConfigPreviewFixtures``, once it has read what it shows.
enum DashboardConfigSnapshotPage: String, CaseIterable {
    case areas
    case area
    case devices
    case device
    case entities
    case integrations
    case integration
    case automations
    case automation
    case scenes
    case scripts
    case helpers
    case labels
    case categories
    case tags
    case people
    case zones
    case users

    /// The page on a host of its own, in a stack, as the app pushes it.
    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
        NavigationStack {
            switch self {
            case .areas:
                DashboardAreasPage(host: host)
            case .area:
                DashboardAreaPage(host: host, areaId: "living_room")
            case .devices:
                DashboardDevicesPage(host: host)
            case .device:
                DashboardDevicePage(host: host, deviceId: "ceiling_light")
            case .entities:
                DashboardEntitiesPage(host: host)
            case .integrations:
                DashboardIntegrationsPage(host: host)
            case .integration:
                DashboardIntegrationPage(host: host, domain: "zha")
            case .automations:
                DashboardAutomationsPage(host: host, kind: .automation)
            case .automation:
                DashboardAutomationDetailPage(host: host, entityId: "automation.morning_lights")
            case .scenes:
                DashboardAutomationsPage(host: host, kind: .scene)
            case .scripts:
                DashboardAutomationsPage(host: host, kind: .script)
            case .helpers:
                DashboardHelpersPage(host: host)
            case .labels:
                DashboardLabelsPage(host: host)
            case .categories:
                DashboardCategoriesPage(host: host, scope: .automation)
            case .tags:
                DashboardTagsPage(host: host)
            case .people:
                DashboardPeoplePage(host: host)
            case .zones:
                DashboardZonesPage(host: host)
            case .users:
                DashboardUsersPage(host: host)
            }
        }
        .environmentObject(host.context)
    }

    /// How much of the page is drawn: a phone's screen, or all of a long page.
    var size: CGSize {
        switch self {
        case .area: CGSize(width: PanelSnapshotRenderer.phone.width, height: 1500)
        case .device: CGSize(width: PanelSnapshotRenderer.phone.width, height: 1500)
        case .entities, .devices: CGSize(width: PanelSnapshotRenderer.phone.width, height: 1800)
        default: PanelSnapshotRenderer.phone
        }
    }
}
