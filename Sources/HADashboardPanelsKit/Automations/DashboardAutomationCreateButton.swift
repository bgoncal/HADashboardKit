import HADashboardUIKit
import SwiftUI

/// The button of the automations, scripts and scenes pages that creates one (the frontend's
/// "Create automation"): it leads to the editor of a new one, by its address
/// (`/config/automation/edit/new`), which the host pushes when it draws it.
struct DashboardAutomationCreateButton<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dashboardConfigDestination) private var destination
    @ObservedObject var host: Host
    let kind: ConfigAutomationKind

    private var route: AutomationsRoute {
        switch kind {
        case .automation: .automationEditor(id: nil)
        case .script: .scriptEditor(id: nil)
        case .scene: .sceneEditor(id: nil)
        }
    }

    private var title: String {
        switch kind {
        case .automation: strings.editor.createAutomation
        case .script: strings.editor.createScript
        case .scene: strings.editor.createScene
        }
    }

    var body: some View {
        if let page = destination(route.address) {
            NavigationLink {
                page
            } label: {
                Label(title, systemSymbol: .plus)
            }
        } else {
            Button {
                host.presentUnavailable(title)
            } label: {
                Label(title, systemSymbol: .plus)
            }
        }
    }
}

#Preview {
    NavigationStack {
        Text(verbatim: "")
            .toolbar {
                DashboardAutomationCreateButton(
                    host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                    kind: .automation
                )
            }
    }
}
