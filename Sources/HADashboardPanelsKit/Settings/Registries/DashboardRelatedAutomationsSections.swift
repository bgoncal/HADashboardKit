import HADashboardUIKit
import SwiftUI

/// The automations, scenes and scripts something has to do with, a section each, as a device's
/// page lists them.
struct DashboardRelatedAutomationsSections<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var host: Host
    let related: RelatedItems

    var body: some View {
        section(strings.config.automationsHeading, none: strings.config.automationsNone, ids: related[.automation])
        section(strings.config.scenesHeading, none: strings.config.scenesNone, ids: related[.scene])
        section(strings.config.scriptsHeading, none: strings.config.scriptsNone, ids: related[.script])
    }

    private func section(_ title: String, none: String, ids: [String]) -> some View {
        Section(title) {
            if ids.isEmpty {
                DashboardConfigEmptyRow(text: none)
            }
            ForEach(ids, id: \.self) { entityId in
                DashboardAutomationLink(host: host, entityId: entityId)
            }
        }
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardRelatedAutomationsSections(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                related: RelatedItems(ids: [.automation: ["automation.morning_lights"]])
            )
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
