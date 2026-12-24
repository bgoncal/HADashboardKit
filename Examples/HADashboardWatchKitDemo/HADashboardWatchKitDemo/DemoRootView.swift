import HADashboardWatchKit
import SwiftUI

/// The preview home's dashboard, which leads to a page of its own.
struct DemoRootView: View {
    @StateObject private var host = DemoHost()

    var body: some View {
        NavigationStack(path: $host.path) {
            WatchDashboardView(view: WatchDashboardPreviewFixtures.home)
                // For screenshots: opens at the areas.
                .defaultScrollAnchor(CommandLine.arguments.contains("--bottom") ? .bottom : .top)
                .navigationTitle("Home")
                .navigationDestination(for: String.self) { _ in
                    WatchDashboardView(view: WatchDashboardPreviewFixtures.view)
                        .navigationTitle("Living room")
                }
        }
        .environmentObject(host.context)
        .alert(
            host.message ?? "",
            isPresented: Binding(get: { host.message != nil }, set: { if !$0 { host.message = nil } })
        ) {
            Button("OK", role: .cancel) {}
        }
        .task {
            // For screenshots: opens on the second page.
            if CommandLine.arguments.contains("--page") {
                host.path = ["living-room"]
            }
        }
    }
}

#Preview {
    DemoRootView()
}
