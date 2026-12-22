import HADashboardUIKit
import SwiftUI

/// The page of the Radio frequency panel at a route.
public struct RadioFrequencyRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: RadioFrequencyRoute
    @ObservedObject private var host: Host

    public init(route: RadioFrequencyRoute, host: Host) {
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
        RadioFrequencyRouteView(route: .dashboard, host: DashboardPanelsPreviewHost())
    }
}
