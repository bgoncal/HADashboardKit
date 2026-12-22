import HADashboardUIKit
import SwiftUI

/// The page of the radio frequency panel at a route.
public struct RadioFrequencyRouteView<Host: DashboardIntegrationsHost>: View {
    private let route: RadioFrequencyRoute
    @ObservedObject private var host: Host

    public init(route: RadioFrequencyRoute, host: Host) {
        self.route = route
        self.host = host
    }

    public var body: some View {
        RadioFrequencyPage(host: host, showsDevices: route == .devices)
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        RadioFrequencyRouteView(route: .dashboard, host: host)
    }
    .integrationsDestination(host: host)
    .environmentObject(host.context)
}
