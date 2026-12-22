import HADashboardUIKit
import SwiftUI

/// The page of the MQTT panel at a route.
public struct MQTTRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: MQTTRoute
    @ObservedObject private var host: Host

    public init(route: MQTTRoute, host: Host) {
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
        MQTTRouteView(route: .dashboard, host: DashboardPanelsPreviewHost())
    }
}
