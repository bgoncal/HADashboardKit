import HADashboardUIKit
import SwiftUI

/// The automation editor of Home Assistant's settings (`ha-automation-editor`):
/// `/config/automation/edit/<id>`, `/config/automation/edit/new` and, read-only,
/// `/config/automation/show/<entity_id>`.
public struct DashboardAutomationEditorPage<Host: DashboardAutomationsHost>: View {
    @ObservedObject private var host: Host
    private let source: DashboardEditorSource

    /// - Parameter isExpanded: the frontend's `?expanded=1`, which unfolds every row; the rows
    ///   here open on a screen of their own, so there is nothing to unfold.
    public init(host: Host, source: DashboardEditorSource, isExpanded: Bool = false) {
        self.host = host
        self.source = source
    }

    public var body: some View {
        DashboardConfigEditorView(host: host, kind: .automation, source: source)
    }
}

#Preview {
    NavigationStack {
        DashboardAutomationEditorPage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            source: .stored(id: "1700000000001")
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
