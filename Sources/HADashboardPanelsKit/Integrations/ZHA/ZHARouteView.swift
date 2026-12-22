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
            HAEmptyStateView(icon: .alertCircleOutlineIcon)
        }
    }
}

#Preview {
    NavigationStack {
        ZHARouteView(route: .dashboard, host: DashboardPanelsPreviewHost())
    }
}
