import HADashboardWatchKit
import SwiftUI

@main
struct HADashboardWatchKitDemoApp: App {
    init() {
        MaterialDesignIcons.register()
    }

    var body: some Scene {
        WindowGroup {
            DemoRootView()
        }
    }
}
