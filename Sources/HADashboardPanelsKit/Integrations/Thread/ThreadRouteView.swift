import HADashboardUIKit
import SwiftUI

/// The page of the Thread panel at a route.
public struct ThreadRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: ThreadRoute
    @ObservedObject private var host: Host

    public init(route: ThreadRoute, host: Host) {
        self.route = route
        self.host = host
    }

    public var body: some View {
        switch route {
        case .dashboard, .networkInfo:
            HAEmptyStateView(icon: .alertCircleOutlineIcon)
        }
    }
}

#Preview {
    NavigationStack {
        ThreadRouteView(route: .dashboard(configEntryId: nil), host: DashboardPanelsPreviewHost())
    }
}
