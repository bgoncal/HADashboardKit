import HADashboardUIKit
import SwiftUI

/// The blueprints page of Home Assistant's settings (`ha-blueprint-overview`).
public struct DashboardBlueprintsPage<Host: DashboardAutomationsHost>: View {
    @ObservedObject private var host: Host
    private let importURL: String?
    private let opensImport: Bool

    /// - Parameters:
    ///   - opensImport: whether the page opens on its import sheet, as
    ///     `/config/blueprint/dashboard/import` does.
    ///   - importURL: the address the import sheet starts with.
    public init(host: Host, opensImport: Bool = false, importURL: String? = nil) {
        self.host = host
        self.opensImport = opensImport
        self.importURL = importURL
    }

    public var body: some View {
        ProgressView()
    }
}
