import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Each step of a data entry flow, and the lists flows start from, as the snapshot tests draw them
/// on the fixture host, in a stack as a sheet shows them.
enum DashboardFlowSnapshotPage: String, CaseIterable {
    case form
    case menu
    case progress
    case external
    case createEntry
    case abort
    case failed
    case options
    case repair
    case addIntegration
    case createHelper

    /// Taller than a phone for the form, so the whole of it is drawn.
    var size: CGSize {
        self == .form ? CGSize(width: 402, height: 1300) : PanelSnapshotRenderer.phone
    }

    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
        NavigationStack {
            switch self {
            case .form:
                DashboardDataEntryFlowPage(host: host, start: .config(handler: "mqtt"))
            case .menu:
                DashboardDataEntryFlowPage(host: host, start: .config(handler: "zha"))
            case .progress:
                DashboardDataEntryFlowPage(
                    host: host,
                    start: .resume(type: .configFlow, flowId: "esphome", handler: "esphome")
                )
            case .external:
                DashboardDataEntryFlowPage(host: host, start: .config(handler: "spotify"))
            case .createEntry:
                DashboardDataEntryFlowPage(host: host, start: .config(handler: "sun"))
            case .abort:
                DashboardDataEntryFlowPage(host: host, start: .config(handler: "hue"))
            case .failed:
                DashboardDataEntryFlowPage(
                    host: host,
                    model: DashboardDataEntryFlowModel(start: .config(handler: "made_up")) { _ in
                        .failure(DashboardPanelError(message: "Invalid handler specified"))
                    }
                )
            case .options:
                DashboardDataEntryFlowPage(host: host, start: .options(entryId: "01JHUE", domain: "hue"))
            case .repair:
                DashboardDataEntryFlowPage(
                    host: host,
                    start: .repair(
                        domain: "homeassistant",
                        issueId: "deprecated_yaml_command_line",
                        translationKey: "deprecated_yaml",
                        placeholders: ["domain": "command_line"]
                    )
                )
            case .addIntegration:
                DashboardAddIntegrationPage(host: host)
            case .createHelper:
                DashboardCreateHelperPage(host: host)
            }
        }
        .environmentObject(host.context)
    }
}
