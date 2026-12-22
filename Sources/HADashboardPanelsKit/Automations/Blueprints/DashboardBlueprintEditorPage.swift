import HADashboardUIKit
import SwiftUI

/// A blueprint's own page (`ha-blueprint-editor`, `/config/blueprint/edit/<path>`).
public struct DashboardBlueprintEditorPage<Host: DashboardAutomationsHost>: View {
    @ObservedObject private var host: Host
    private let path: String

    /// - Parameter path: the blueprint's path, as the address has it.
    public init(host: Host, path: String) {
        self.host = host
        self.path = path
    }

    public var body: some View {
        ProgressView()
    }
}
