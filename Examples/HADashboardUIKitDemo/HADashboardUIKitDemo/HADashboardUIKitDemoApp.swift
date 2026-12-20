import SwiftUI

/// Browses the preview home's dashboard, drawn by HADashboardUIKit outside the Home Assistant app:
/// no server is needed.
@main
struct HADashboardUIKitDemoApp: App {
    var body: some Scene {
        WindowGroup {
            DemoRootView()
        }
    }
}
