import HADashboardUIKit
import SwiftUI

/// The page of the Infrared panel at a route.
public struct InfraredRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: InfraredRoute
    @ObservedObject private var host: Host

    public init(route: InfraredRoute, host: Host) {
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
        InfraredRouteView(route: .dashboard, host: DashboardPanelsPreviewHost())
    }
}
