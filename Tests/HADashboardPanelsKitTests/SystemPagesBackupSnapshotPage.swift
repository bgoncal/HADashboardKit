import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Each of the backups' pages the snapshot tests draw, on the fixture host, once it has read
/// what it shows.
enum SystemPagesBackupSnapshotPage: String, CaseIterable {
    /// The overview: the last backup went well.
    case overview
    /// The overview while the manager makes a backup after one that failed.
    case overviewCreating = "overview-creating"
    /// Every backup.
    case backups
    /// The backups a link narrowed to the manual ones.
    case backupsManual = "backups-manual"
    /// A backup's details.
    case details
    /// The details of a backup that did not reach every location.
    case detailsFailed = "details-failed"
    /// A backup the server does not know.
    case detailsNotFound = "details-not-found"
    /// The automatic backups' settings.
    case settings
    /// Restoring: what is about to happen.
    case restore
    /// Restoring a backup whose key the system does not hold.
    case restoreKey = "restore-key"
    /// A manual backup: what it holds.
    case generateData = "generate-data"
    /// A manual backup: its name and where it is kept.
    case generateLocations = "generate-locations"
    /// The key a download asks for, refused.
    case downloadKey = "download-key"
    /// A location whose backups are encrypted.
    case location
    /// A location the server does not know.
    case locationNotFound = "location-not-found"

    var size: CGSize {
        switch self {
        case .settings: CGSize(width: 402, height: 1900)
        case .details, .detailsFailed, .generateData: CGSize(width: 402, height: 1000)
        default: PanelSnapshotRenderer.phone
        }
    }

    @MainActor
    func view() -> some View {
        let host = DashboardSystemPagesPreviewHost()
        switch self {
        case .overviewCreating:
            host.answers["backup/info"] = SystemPagesBackupFixtures.info.merging([
                "state": "create_backup",
                "last_completed_automatic_backup": "2026-01-01T00:00:00+00:00",
            ])
        case .detailsFailed:
            host.answers["backup/details"] = ["backup": SystemPagesBackupFixtures.failedBackup]
        case .detailsNotFound:
            host.answers["backup/details"] = .object(["backup": .null])
        default:
            break
        }
        return NavigationStack {
            page(host)
        }
        .environmentObject(host.context)
        .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
    }

    @MainActor
    @ViewBuilder
    private func page(_ host: DashboardSystemPagesPreviewHost) -> some View {
        let backup = SystemPagesBackupFixtures.automaticBackup
        switch self {
        case .overview, .overviewCreating:
            SystemPagesRouteView(route: .backupOverview, host: host)
        case .backups:
            SystemPagesRouteView(route: .backups(SystemPagesQuery()), host: host)
        case .backupsManual:
            SystemPagesRouteView(route: .backups(SystemPagesQuery("type=manual")), host: host)
        case .details, .detailsFailed, .detailsNotFound:
            SystemPagesRouteView(route: .backupDetails(id: "a1"), host: host)
        case .settings:
            SystemPagesRouteView(route: .backupSettings, host: host)
        case .location:
            SystemPagesRouteView(route: .backupLocation(agentId: "google_drive.home"), host: host)
        case .locationNotFound:
            SystemPagesRouteView(route: .backupLocation(agentId: "hassio.gone"), host: host)
        case .restore:
            DashboardBackupRestoreView(
                host: host,
                backup: backup,
                selection: BackupRestoreSelection(homeAssistant: true),
                asksForKey: false
            )
        case .restoreKey:
            DashboardBackupRestoreView(
                host: host,
                backup: backup,
                selection: BackupRestoreSelection(homeAssistant: true),
                asksForKey: true
            )
        case .generateData:
            DashboardBackupGenerateView(
                host: host,
                agents: SystemPagesBackupFixtures.agentList,
                password: nil,
                hasSupervisor: true
            ) { _ in }
        case .generateLocations:
            DashboardBackupGenerateView(
                host: host,
                agents: SystemPagesBackupFixtures.agentList,
                password: nil,
                hasSupervisor: true,
                startsOnLocations: true
            ) { _ in }
        case .downloadKey:
            DashboardBackupDownloadKeyView(
                host: host,
                backupId: "a1",
                agentId: "backup.local",
                error: "Incorrect encryption key"
            )
        }
    }
}
