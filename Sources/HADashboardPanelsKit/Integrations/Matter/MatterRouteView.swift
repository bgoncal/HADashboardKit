import HADashboardUIKit
import SwiftUI

/// The page of the Matter panel at a route.
public struct MatterRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: MatterRoute
    @ObservedObject private var host: Host

    public init(route: MatterRoute, host: Host) {
        self.route = route
        self.host = host
    }

    public var body: some View {
        switch route {
        case .dashboard, .add, .options, .visualization:
            HAEmptyStateView(icon: .alertCircleOutlineIcon)
        }
    }
}

#Preview {
    NavigationStack {
        MatterRouteView(route: .dashboard, host: DashboardPanelsPreviewHost())
    }
}
