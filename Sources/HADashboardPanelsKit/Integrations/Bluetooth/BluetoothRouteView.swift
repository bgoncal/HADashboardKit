import HADashboardUIKit
import SwiftUI

/// The page of the Bluetooth panel at a route.
public struct BluetoothRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: BluetoothRoute
    @ObservedObject private var host: Host

    public init(route: BluetoothRoute, host: Host) {
        self.route = route
        self.host = host
    }

    public var body: some View {
        switch route {
        case .dashboard:
            BluetoothDashboardPage(host: host)
        case .adapterInfo:
            BluetoothAdapterInfoPage(host: host)
        case let .advertisementMonitor(address):
            BluetoothAdvertisementMonitorPage(host: host, address: address)
        case let .connectionMonitor(source):
            BluetoothConnectionMonitorPage(host: host, source: source)
        case .visualization:
            BluetoothVisualizationPage(host: host)
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        BluetoothRouteView(route: .dashboard, host: host)
    }
    .integrationsDestination(host: host)
}
