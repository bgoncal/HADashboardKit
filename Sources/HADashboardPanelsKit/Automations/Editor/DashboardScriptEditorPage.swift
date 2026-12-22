import HADashboardUIKit
import SwiftUI

/// The script editor of Home Assistant's settings (`ha-script-editor`):
/// `/config/script/edit/<object id>`, `/config/script/edit/new` and, read-only,
/// `/config/script/show/<entity_id>`.
public struct DashboardScriptEditorPage<Host: DashboardAutomationsHost>: View {
    @ObservedObject private var host: Host
    private let source: DashboardEditorSource

    /// - Parameter isExpanded: the frontend's `?expanded=1`, which unfolds every row; the rows
    ///   here open on a screen of their own, so there is nothing to unfold.
    public init(host: Host, source: DashboardEditorSource, isExpanded: Bool = false) {
        self.host = host
        self.source = source
    }

    public var body: some View {
        DashboardConfigEditorView(host: host, kind: .script, source: source)
    }
}

#Preview {
    NavigationStack {
        DashboardScriptEditorPage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            source: .stored(id: "goodnight")
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
