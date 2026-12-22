import HADashboardUIKit
import SwiftUI

/// What the backups' pages all work out the same way: whether the server runs a Supervisor, what
/// a location is called, how a size is written.
@MainActor
enum DashboardBackupSupport {
    /// `computeBackupAgentName`: this system in the page's words, a network storage by its name,
    /// another by its integration's.
    static func name(
        of agentId: String,
        among agents: [BackupAgent],
        host: some DashboardSystemPagesHost,
        strings: SystemPagesBackupStrings
    ) -> String {
        BackupAgent.name(of: agentId, among: agents, integrationName: host.context.presenter.integrationName)
            ?? strings.thisSystem
    }

    /// `bytesToString`
    static func size(_ bytes: Double, locale: Locale) -> String {
        Measurement(value: bytes, unit: UnitInformationStorage.bytes).formatted(.byteCount(style: .file).locale(locale))
    }

    /// The icon of a location: a disk, a network storage, or its integration's.
    static func icon(of agentId: String) -> MaterialDesignIcons {
        BackupAgent.isLocal(agentId) ? .harddiskIcon : BackupAgent.isNetworkMount(agentId) ? .nasIcon : .cloudIcon
    }
}
