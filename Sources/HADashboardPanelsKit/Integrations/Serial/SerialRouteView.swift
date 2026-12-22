import HADashboardUIKit
import SwiftUI

/// The page of the Serial panel at a route.
public struct SerialRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: SerialRoute
    @ObservedObject private var host: Host

    public init(route: SerialRoute, host: Host) {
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
        SerialRouteView(route: .dashboard, host: DashboardPanelsPreviewHost())
    }
}
