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
            HAEmptyStateView(icon: .alertCircleOutlineIcon)
        }
    }
}

#Preview {
    NavigationStack {
        BluetoothRouteView(route: .dashboard, host: DashboardPanelsPreviewHost())
    }
}
