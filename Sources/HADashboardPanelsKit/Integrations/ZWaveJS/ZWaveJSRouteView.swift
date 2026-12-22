import HADashboardUIKit
import SwiftUI

/// The page of the Z-Wave panel at a route.
public struct ZWaveJSRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: ZWaveJSRoute
    @ObservedObject private var host: Host

    public init(route: ZWaveJSRoute, host: Host) {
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
        ZWaveJSRouteView(route: .dashboard, host: DashboardPanelsPreviewHost())
    }
}
