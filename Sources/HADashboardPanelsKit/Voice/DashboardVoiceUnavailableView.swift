import HADashboardUIKit
import SwiftUI

/// What an address of this part of the settings draws while its page has no native version: the
/// host is told, as for any other page it cannot show, and the page says what it is.
struct DashboardVoiceUnavailableView<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @ObservedObject var host: Host

    var body: some View {
        HAEmptyStateView(icon: .cloudOutlineIcon, heading: strings.cloud.title)
            .navigationTitle(strings.cloud.title)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                host.presentUnavailable(strings.cloud.title)
            }
    }
}

#Preview {
    NavigationStack {
        DashboardVoiceUnavailableView(host: DashboardVoicePreviewHost())
    }
}
