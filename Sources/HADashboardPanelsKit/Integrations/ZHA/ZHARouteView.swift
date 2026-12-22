import HADashboardUIKit
import SwiftUI

/// The page of the Zigbee panel at a route.
public struct ZHARouteView<Host: DashboardIntegrationsHost>: View {
    private let route: ZHARoute
    @ObservedObject private var host: Host

    public init(route: ZHARoute, host: Host) {
        self.route = route
        self.host = host
    }

    public var body: some View {
        switch route {
        case .dashboard:
            ZHADashboardPage(host: host)
        case let .add(viaIEEE):
            ZHAAddDevicesPage(host: host, viaIEEE: viaIEEE)
        case .groups:
            ZHAGroupsPage(host: host)
        case let .group(id):
            ZHAGroupPage(host: host, groupId: id)
        case .addGroup:
            ZHAAddGroupPage(host: host)
        case let .device(ieee, tab):
            ZHADevicePage(host: host, ieee: ieee, tab: tab)
        case let .visualization(deviceId):
            ZHAVisualizationPage(host: host, deviceId: deviceId)
        case .options:
            ZHAOptionsPage(host: host)
        case .networkInfo:
            ZHANetworkInfoPage(host: host)
        case .networkHealth:
            ZHANetworkHealthPage(host: host)
        case let .section(id):
            ZHAConfigSectionPage(host: host, sectionId: id)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZHARouteView(route: .dashboard, host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
