import SwiftUI

/// Shows what HADashboardRuntimeKit works out of a server's answers, outside the Home Assistant app:
/// the dashboards it generates and what its entity rules say. No server is needed.
@main
struct HADashboardRuntimeKitDemoApp: App {
    var body: some Scene {
        WindowGroup {
            DemoRootView()
        }
    }
}
