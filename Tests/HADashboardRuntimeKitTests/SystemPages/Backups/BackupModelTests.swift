import Foundation
import HADashboardRuntimeKit
import Testing

@Suite
struct BackupModelTests {
    @Test
    func vocabularies() {
        #expect(BackupManagerState.allCases.map(\.rawValue)
            == ["idle", "create_backup", "blocked", "receive_backup", "restore_backup", "unknown"])
        #expect(BackupType.allCases.map(\.rawValue) == ["automatic", "manual", "app_update", "unknown"])
        #expect(BackupFolder.allCases.map(\.rawValue) == ["media", "share", "ssl", "addons/local", "unknown"])
        #expect(BackupDay.allCases.map(\.rawValue) == ["mon", "tue", "wed", "thu", "fri", "sat", "sun", "unknown"])
        #expect(BackupScheduleRecurrence.allCases.map(\.rawValue) == ["never", "daily", "custom_days", "unknown"])
        #expect(BackupDownload.CheckFailure.allCases.map(\.rawValue)
            == ["password_incorrect", "decrypt_not_supported", "unknown"])
        #expect(BackupDownload.CheckFailure(code: "home_assistant_error") == .unknown)
        #expect(BackupDownload.CheckFailure(code: nil) == .unknown)
    }

    /// The demo server's `backup/info`, with a second backup that failed to reach a location.
    private static let info: HADashboardValue = [
        "backups": [
            [
                "addons": [["name": "Test", "slug": "test", "version": "1.0.0"]],
                "backup_id": "abc123",
                "date": "1970-01-01T00:00:00Z",
                "database_included": false,
                "extra_metadata": [:],
                "folders": ["media", "share"],
                "homeassistant_included": true,
                "homeassistant_version": "2024.12.0",
                "name": "Kitchen sink syncer",
                "agents": ["kitchen_sink.syncer": ["protected": false, "size": 1234]],
                "failed_addons": [],
                "failed_agent_ids": [],
                "failed_folders": [],
            ],
            [
                "backup_id": "auto",
                "date": "2026-12-21T04:45:00.123456+00:00",
                "name": "Automatic backup",
                "agents": [
                    "google_drive.home": ["protected": true, "size": 20],
                    "hassio.share": ["protected": true, "size": 30],
                    "hassio.local": ["protected": true, "size": 10],
                ],
                "failed_agent_ids": ["cloud.cloud"],
                "failed_addons": [["slug": "core_ssh", "name": "SSH"]],
                "failed_folders": ["ssl"],
                "extra_metadata": ["supervisor.app_update": "core_ssh"],
                "with_automatic_settings": true,
                "database_included": true,
                "homeassistant_included": true,
            ],
        ],
        "last_attempted_automatic_backup": "2026-12-21T04:45:00+00:00",
        "last_completed_automatic_backup": "2026-12-20T04:45:00+00:00",
        "state": "create_backup",
        "agent_errors": ["cloud.cloud": "Not logged in"],
    ]

    @Test
    func readsTheBackups() throws {
        let overview = BackupOverview(value: Self.info)
        #expect(overview.backups.map(\.id) == ["auto", "abc123"])
        #expect(overview.state == .createBackup)
        #expect(overview.lastAutomaticBackupFailed)
        #expect(overview.agentErrors == ["cloud.cloud": "Not logged in"])
        let automatic = try #require(overview.lastAutomaticBackup)
        #expect(automatic.agents.map(\.id) == ["hassio.local", "hassio.share", "google_drive.home", "cloud.cloud"])
        #expect(automatic.agents.map(\.succeeded) == [true, true, true, false])
        #expect(automatic.size == 30)
        #expect(automatic.failedAgentIds == ["cloud.cloud"])
        #expect(automatic.failedAddons == [BackupAddon(slug: "core_ssh", name: "SSH")])
        #expect(automatic.hasFailures)
        #expect(automatic.type(hasSupervisor: true) == .automatic)
        let manual = overview.backups[1]
        #expect(manual.type(hasSupervisor: true) == .manual)
        #expect(manual.addons == [BackupAddon(slug: "test", name: "Test", version: "1.0.0")])
        #expect(manual.folders == ["media", "share"])
        #expect(!manual.hasFailures)
        #expect(BackupOverview(value: ["state": "something_new"]).state == .unknown)
        #expect(BackupContent(value: ["name": "No id"]) == nil)
    }

    @Test
    func anAppUpdateBackupNeedsASupervisor() {
        let backup = BackupContent(id: "u", name: "Update", date: Date(), isAppUpdate: true)
        #expect(backup.type(hasSupervisor: true) == .appUpdate)
        #expect(backup.type(hasSupervisor: false) == .manual)
    }

    @Test
    func countsAndFilters() {
        let overview = BackupOverview(value: Self.info)
        #expect(overview.summary(of: .automatic, hasSupervisor: true).count == 1)
        #expect(overview.summary(of: .automatic, hasSupervisor: true).size == 30)
        #expect(overview.summary(of: .manual, hasSupervisor: true).size == 1234)
        #expect(overview.filtered(search: "", types: [], hasSupervisor: true).count == 2)
        #expect(overview.filtered(search: "kitchen SINK", types: [], hasSupervisor: true).map(\.id) == ["abc123"])
        #expect(overview.filtered(search: "", types: [.automatic], hasSupervisor: true).map(\.id) == ["auto"])
        #expect(overview.filtered(search: "kitchen", types: [.automatic], hasSupervisor: true).isEmpty)
    }

    @Test
    func agents() {
        let agents = BackupAgent.list(value: [
            "agents": [
                ["agent_id": "google_drive.home", "name": "home"],
                ["agent_id": "google_drive.work", "name": "work"],
                ["agent_id": "cloud.cloud", "name": "cloud"],
                ["agent_id": "hassio.share", "name": "share"],
                ["agent_id": "hassio.local", "name": "local"],
            ],
        ])
        #expect(agents.map(\.id)
            == ["hassio.local", "hassio.share", "cloud.cloud", "google_drive.home", "google_drive.work"])
        #expect(BackupAgent.isLocal("backup.local"))
        #expect(BackupAgent.isLocal("hassio.local"))
        #expect(BackupAgent.isNetworkMount("hassio.share"))
        #expect(!BackupAgent.isNetworkMount("hassio.local"))
        #expect(BackupAgent.preferredForDownload(["cloud.cloud", "hassio.share", "hassio.local"]) == "hassio.local")
        #expect(BackupAgent.preferredForDownload(["cloud.cloud", "hassio.share"]) == "hassio.share")
        #expect(BackupAgent.preferredForDownload(["cloud.cloud"]) == "cloud.cloud")
        #expect(BackupAgent.preferredForDownload([]) == nil)
        let name: (String) -> String? = { id in
            BackupAgent.name(of: id, among: agents) { $0 == "cloud" ? "Home Assistant Link" : "Google Drive" }
        }
        #expect(name("hassio.local") == nil)
        #expect(name("hassio.share") == "share")
        #expect(name("cloud.cloud") == "Home Assistant Link")
        #expect(name("google_drive.work") == "Google Drive: work")
    }

    @Test
    func readsTheSettings() {
        let settings = BackupSettings(value: [
            "config": [
                "agents": ["hassio.share": ["protected": false], "cloud.cloud": ["protected": true]],
                "automatic_backups_configured": true,
                "create_backup": [
                    "agent_ids": ["hassio.local", "cloud.cloud"],
                    "include_addons": ["core_ssh"],
                    "include_all_addons": false,
                    "include_database": true,
                    "include_folders": ["media"],
                    "password": "KEY",
                ],
                "retention": ["copies": 3],
                "schedule": ["days": ["mon", "someday"], "recurrence": "custom_days", "time": "03:30:00"],
            ],
        ])
        #expect(settings.automaticBackupsConfigured)
        #expect(settings.agentIds == ["hassio.local", "cloud.cloud"])
        #expect(settings.includeAddons == ["core_ssh"])
        #expect(settings.includeFolders == ["media"])
        #expect(settings.password == "KEY")
        #expect(settings.retention == BackupRetention(copies: 3))
        #expect(settings.recurrence == .customDays)
        #expect(settings.days == [.mon, .unknown])
        #expect(settings.time == "03:30:00")
        #expect(settings.unprotectedAgentIds == ["hassio.share"])
        #expect(BackupSettings(value: ["config": ["schedule": ["recurrence": "hourly"]]]).recurrence == .unknown)
    }

    @Test
    func restoring() throws {
        let backup = try #require(BackupOverview(value: Self.info).backups.last)
        var selection = BackupRestoreSelection()
        #expect(selection.isEmpty)
        selection.homeAssistant = true
        selection.addons = ["test", "gone"]
        selection.folders = ["share"]
        #expect(!selection.isEmpty)
        let withSupervisor = try #require(selection.parameters(of: backup, password: "k", hasSupervisor: true))
        #expect(withSupervisor.value == [
            "backup_id": "abc123",
            "agent_id": "kitchen_sink.syncer",
            "password": "k",
            "restore_addons": ["test"],
            "restore_database": false,
            "restore_folders": ["share"],
            "restore_homeassistant": true,
        ])
        let without = try #require(selection.parameters(of: backup, password: nil, hasSupervisor: false))
        #expect(without.value == [
            "backup_id": "abc123",
            "agent_id": "kitchen_sink.syncer",
            "restore_database": false,
            "restore_homeassistant": true,
        ])
        #expect(selection.parameters(
            of: BackupContent(id: "x", name: "x", date: Date()),
            password: nil,
            hasSupervisor: false
        ) == nil)
    }

    @Test
    func aManualBackup() {
        var draft = BackupGenerateDraft()
        let all = ["backup.local", "cloud.cloud"]
        #expect(!draft.hasNoData(hasSupervisor: false))
        #expect(draft.canCreate(allAgentIds: all))
        #expect(draft.parameters(allAgentIds: all, password: "key", hasSupervisor: false).value == [
            "agent_ids": ["backup.local", "cloud.cloud"],
            "include_database": true,
            "include_homeassistant": true,
            "name": "",
            "password": "key",
        ])
        draft.includeHomeAssistant = false
        draft.includeDatabase = false
        #expect(draft.hasNoData(hasSupervisor: false))
        #expect(!draft.hasNoData(hasSupervisor: true))
        #expect(draft.disabledAgentIds(among: all) == ["cloud.cloud"])
        draft.includeFolders = ["media"]
        draft.includeAllAddons = false
        draft.includeAddons = ["core_ssh"]
        draft.name = "Media only"
        #expect(draft.parameters(allAgentIds: all, password: "", hasSupervisor: true).value == [
            "agent_ids": ["backup.local"],
            "include_addons": ["core_ssh"],
            "include_all_addons": false,
            "include_database": false,
            "include_folders": ["media"],
            "include_homeassistant": false,
            "name": "Media only",
        ])
        draft.usesAllAgents = false
        #expect(!draft.canCreate(allAgentIds: all))
        // The history always comes with the settings.
        draft.includeDatabase = true
        #expect(draft.parameters(allAgentIds: all, password: nil, hasSupervisor: false).includeHomeAssistant == true)
    }

    @Test
    func downloading() throws {
        let backup = BackupContent(id: "a1", name: "a", date: Date(), agents: [
            BackupContentAgent(id: "cloud.cloud", isProtected: true),
            BackupContentAgent(id: "backup.local", isProtected: false),
        ])
        let local = try #require(BackupDownload.start(backup, agentId: nil, storedKey: "key"))
        #expect(local.agentId == "backup.local")
        #expect(local.step == .download)
        let cloud = try #require(BackupDownload.start(backup, agentId: "cloud.cloud", storedKey: "key"))
        #expect(cloud.step == .checkStoredKey("key"))
        #expect(BackupDownload.start(backup, agentId: "cloud.cloud", storedKey: nil)?.step == .askForKey)
        #expect(BackupDownload.start(backup, agentId: "cloud.cloud", storedKey: "")?.step == .askForKey)
        #expect(BackupDownload.start(BackupContent(id: "x", name: "x", date: Date()), agentId: nil, storedKey: nil)
            == nil)
        #expect(BackupDownload.path(backupId: "a1", agentId: "backup.local", password: nil)
            == "/api/backup/download/a1?agent_id=backup.local")
        #expect(BackupDownload.path(backupId: "a1", agentId: "cloud.cloud", password: "key")
            == "/api/backup/download/a1?agent_id=cloud.cloud&password=key")
    }
}
