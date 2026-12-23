import HADashboardTVKit
import SwiftUI

/// The preview home's dashboard, with an entity's details over it.
struct DemoRootView: View {
    @StateObject private var host = DemoHost()

    var body: some View {
        TVDashboardView(view: host.view, title: "Preview home", theme: .dark)
            .environmentObject(host.context)
            .environment(\.tvShowsCustomCards, true)
            .preferredColorScheme(.dark)
            .fullScreenCover(isPresented: Binding(
                get: { host.details != nil },
                set: { if !$0 { host.details = nil } }
            )) {
                if let entity = host.details {
                    TVEntityDetailsView(entity: entity, theme: .dark)
                        .environmentObject(host.context)
                }
            }
            .alert(
                host.message ?? "",
                isPresented: Binding(get: { host.message != nil }, set: { if !$0 { host.message = nil } })
            ) {
                Button("OK", role: .cancel) {}
            }
    }
}

#Preview {
    DemoRootView()
}
