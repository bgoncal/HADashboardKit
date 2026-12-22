import HADashboardUIKit
import SwiftUI

/// The page at a route of the system's pages, the developer tools and the discovery browsers,
/// drawn on a host: with ``SystemPagesRoute/init(address:)``, all an app needs to draw them.
///
/// The page is drawn under a navigation bar the caller provides (pushed on a stack, or at the
/// root of a sheet's stack); ``SystemPagesRoute/systemInformation`` is a sheet's content, as the
/// frontend shows it in a dialog over the repairs.
public struct SystemPagesRouteView<Host: DashboardSystemPagesHost>: View {
    private let route: SystemPagesRoute
    @ObservedObject private var host: Host

    public init(route: SystemPagesRoute, host: Host) {
        self.route = route
        self.host = host
    }

    public var body: some View {
        // Each page is erased: one switch over every page's type overflows a device's
        // main-thread stack.
        page
    }

    private var page: AnyView {
        switch route {
        default:
            AnyView(SystemPagesPendingPage(address: route.address))
        }
    }
}

#Preview {
    NavigationStack {
        SystemPagesRouteView(route: .backupOverview, host: DashboardSystemPagesPreviewHost())
    }
}
