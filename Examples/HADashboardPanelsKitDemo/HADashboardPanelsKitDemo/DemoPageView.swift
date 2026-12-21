import HADashboardPanelsKit
import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// One page, as the app would show it, on the fixture host, with a button in its bar that closes
/// it.
struct DemoPageView: View {
    let page: DemoPage
    @ObservedObject var host: DashboardPanelsPreviewHost
    @Environment(\.dismiss) private var dismiss

    /// The host of the pages about the home's registries, over their fixtures.
    @StateObject private var registriesHost = DashboardPanelsPreviewHost(
        context: DashboardConfigPreviewFixtures
            .context
    )

    var body: some View {
        if page.isRegistryPage {
            registryContent
                .environmentObject(registriesHost.context)
        } else {
            content
                .environmentObject(host.context)
        }
    }

    @ViewBuilder
    private var registryContent: some View {
        let host = registriesHost
        switch page {
        case .areas: settings { DashboardAreasPage(host: host) }
        case .devices: settings { DashboardDevicesPage(host: host) }
        case .entities: settings { DashboardEntitiesPage(host: host) }
        case .integrations: settings { DashboardIntegrationsPage(host: host) }
        case .automations: settings { DashboardAutomationsPage(host: host, kind: .automation) }
        case .scenes: settings { DashboardAutomationsPage(host: host, kind: .scene) }
        case .scripts: settings { DashboardAutomationsPage(host: host, kind: .script) }
        case .helpers: settings { DashboardHelpersPage(host: host) }
        case .labels: settings { DashboardLabelsPage(host: host) }
        case .tags: settings { DashboardTagsPage(host: host) }
        case .people: settings { DashboardPeoplePage(host: host) }
        case .zones: settings { DashboardZonesPage(host: host) }
        case .users: settings { DashboardUsersPage(host: host) }
        default: EmptyView()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch page {
        case .calendar:
            DashboardCalendarPage(host: host, title: page.title) { closeItem } menuItems: { menuItem }
        case .todo:
            DashboardTodoPage(host: host, address: "/todo", title: page.title) { closeItem } menuItems: { menuItem }
        case .energy:
            DashboardEnergyPage(host: host, title: page.title) { closeItem } menuItems: { menuItem }
        case .history:
            DashboardHistoryPage(
                host: host,
                address: DashboardPanelsPreviewFixtures.historyAddress,
                title: page.title
            ) { closeItem } menuItems: { menuItem }
        case .logbook:
            DashboardLogbookPage(
                host: host,
                address: DashboardPanelsPreviewFixtures.logbookAddress,
                title: page.title
            ) { closeItem } menuItems: { menuItem }
        case .map:
            DashboardMapPage(host: host, title: page.title) { closeItem } menuItems: { menuItem }
        case .media:
            DashboardMediaBrowserPage(host: host, address: "/media-browser/browser", title: page.title) {
                closeItem
            } menuItems: {
                menuItem
            }
        case .profile:
            DashboardProfilePage(host: host, address: "/profile/general", title: page.title) {
                closeItem
            } menuItems: {
                menuItem
            }
        case .updates:
            settings { DashboardUpdatesPage(host: host) }
        case .repairs:
            settings { DashboardRepairsPage(host: host) }
        case .discoveredDevices:
            settings { DashboardDiscoveredDevicesPage(host: host) }
        case .system:
            settings { DashboardSystemPage(host: host) }
        case .voiceAssistants:
            settings { DashboardVoiceAssistantsPage(host: host) }
        case .dashboards:
            settings { DashboardDashboardsPage(host: host) }
        case .energyConfiguration:
            settings { DashboardEnergyConfigurationPage(host: host) }
        case .tools:
            settings { DashboardToolsPage(host: host) }
        default:
            EmptyView()
        }
    }

    /// A settings page, pushed onto a stack of its own as the app's settings push it.
    private func settings(@ViewBuilder _ page: () -> some View) -> some View {
        NavigationStack {
            page()
                .toolbar { closeItem }
        }
        // The rows of a settings page lead to the other pages of the kit, by their addresses.
        .environment(\.dashboardConfigDestination, DemoConfigDestination.make(host: host))
    }

    @ToolbarContentBuilder
    private var closeItem: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                dismiss()
            } label: {
                Label("Close", systemSymbol: .xmark)
            }
        }
    }

    /// Where the app puts its own menu: here, what the pages said has no native version yet.
    @ToolbarContentBuilder
    private var menuItem: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                if host.unavailable.isEmpty {
                    Text("Nothing asked for yet")
                }
                ForEach(Array(host.unavailable.enumerated()), id: \.offset) { _, name in
                    Text(name)
                }
            } label: {
                Label("Asked for", systemSymbol: .ellipsisCircle)
            }
        }
    }
}

#Preview {
    DemoPageView(page: .todo, host: DashboardPanelsPreviewHost())
}
