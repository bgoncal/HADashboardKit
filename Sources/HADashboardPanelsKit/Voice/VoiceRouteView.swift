import HADashboardUIKit
import SwiftUI

/// The page of a voice assistants' or Home Assistant Cloud's address (``VoiceRoute``), to be pushed
/// in a navigation stack: all the app needs to draw this part of the settings.
public struct VoiceRouteView<Host: DashboardVoiceHost>: View {
    @ObservedObject private var host: Host
    private let route: VoiceRoute

    public init(route: VoiceRoute, host: Host) {
        self.route = route
        self.host = host
    }

    public var body: some View {
        switch route {
        case .assistants:
            DashboardVoiceAssistantsScreen(host: host)
        case let .expose(assistants):
            DashboardVoiceExposePage(host: host, assistants: assistants)
        case let .debugRun(pipelineId):
            DashboardAssistRunDebugPage(host: host, pipelineId: pipelineId)
        case let .debug(pipelineId):
            DashboardAssistDebugPage(host: host, pipelineId: pipelineId)
        case .assistDevices:
            DashboardAssistDevicesPage(host: host)
        case .cloud:
            // Cloud's pages are not drawn yet (``VoiceRoute/hasPage``): the host says so.
            DashboardVoiceUnavailableView(host: host)
        }
    }
}

#Preview {
    NavigationStack {
        VoiceRouteView(route: .assistants, host: DashboardVoicePreviewHost())
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
