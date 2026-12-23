import HADashboardTVKit
import SwiftUI

@main
struct HADashboardTVKitDemoApp: App {
    init() {
        MaterialDesignIcons.register()
    }

    var body: some Scene {
        WindowGroup {
            DemoRootView()
        }
    }
}
