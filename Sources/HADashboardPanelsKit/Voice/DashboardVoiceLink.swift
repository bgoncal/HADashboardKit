import HADashboardUIKit
import SwiftUI

/// Something that leads to another page by its address: the page the host draws for the address
/// when it draws one (``SwiftUICore/EnvironmentValues/dashboardConfigDestination``), else this
/// slice's own page for it, else a navigation the host is asked for (which says so when the page
/// has no native version).
struct DashboardVoiceLink<Host: DashboardVoiceHost, Label: View>: View {
    @Environment(\.dashboardConfigDestination) private var destination
    @ObservedObject var host: Host
    let address: String
    @ViewBuilder let label: () -> Label

    var body: some View {
        if let page = destination(address) {
            NavigationLink {
                page
            } label: {
                label()
            }
        } else if let route = VoiceRoute(address: address) {
            NavigationLink {
                VoiceRouteView(route: route, host: host)
                    .modifier(host.surroundings())
            } label: {
                label()
            }
        } else {
            Button {
                host.context.perform(.navigate(path: address))
            } label: {
                label()
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardVoiceLink(host: DashboardVoicePreviewHost(), address: "/config/voice-assistants/assist/devices") {
            Text(verbatim: "Assist devices")
        }
    }
}
