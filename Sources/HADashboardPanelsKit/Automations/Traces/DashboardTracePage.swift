import HADashboardUIKit
import SwiftUI

/// The traces of an automation or a script (`ha-automation-trace`, `ha-script-trace`).
public struct DashboardTracePage<Host: DashboardAutomationsHost>: View {
    @ObservedObject private var host: Host
    private let domain: AutomationsItemDomain
    private let itemId: String
    private let runId: String?

    /// - Parameters:
    ///   - itemId: the automation's `id`, or the script's object id.
    ///   - runId: the run to open on, the latest when `nil`.
    public init(host: Host, domain: AutomationsItemDomain, itemId: String, runId: String? = nil) {
        self.host = host
        self.domain = domain
        self.itemId = itemId
        self.runId = runId
    }

    public var body: some View {
        ProgressView()
    }
}
