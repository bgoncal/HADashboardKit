import Foundation
import HADashboardRuntimeKit
import Testing

/// The backups' requests, against `src/data/backup.ts`.
@Suite
struct BackupRequestTests {
    @Test
    func reads() {
        #expect(SystemPagesServerRequest.backupInfo.call == .read("backup/info"))
        #expect(SystemPagesServerRequest.backupAgents.call == .read("backup/agents/info"))
        #expect(SystemPagesServerRequest.backupConfig.call == .read("backup/config/info"))
        #expect(SystemPagesServerRequest.backupDetails(id: "a1").call == .read("backup/details", ["backup_id": "a1"]))
        let check = SystemPagesServerRequest.canDecryptBackupOnDownload(
            id: "a1",
            agentId: "backup.local",
            password: "k"
        )
        #expect(check.call == .read(
            "backup/can_decrypt_on_download",
            ["backup_id": "a1", "agent_id": "backup.local", "password": "k"]
        ))
        #expect(!check.changesServer)
        #expect(SystemPagesSubscription.backupEvents.call == .read("backup/subscribe_events"))
    }

    @Test
    func generating() {
        let automatic = SystemPagesServerRequest.generateAutomaticBackup
        #expect(automatic.call.transport == .webSocket(type: "backup/generate_with_automatic_settings"))
        #expect(automatic.call.fields == [:])
        #expect(automatic.changesServer)
        #expect(!automatic.isDestructive)
        let manual = SystemPagesServerRequest.generateBackup(BackupGenerateParameters(
            agentIds: ["backup.local"],
            includeAddons: ["core_mosquitto"],
            includeAllAddons: false,
            includeDatabase: true,
            includeFolders: ["media"],
            includeHomeAssistant: true,
            name: "Mine",
            password: "key"
        ))
        #expect(manual.call.transport == .webSocket(type: "backup/generate"))
        #expect(manual.call.fields == [
            "agent_ids": ["backup.local"],
            "include_addons": ["core_mosquitto"],
            "include_all_addons": false,
            "include_database": true,
            "include_folders": ["media"],
            "include_homeassistant": true,
            "name": "Mine",
            "password": "key",
        ])
        #expect(manual.changesServer)
        #expect(BackupGenerateParameters(agentIds: ["a.b"]).value == ["agent_ids": ["a.b"]])
    }

    @Test
    func deletingAndRestoringAreDestructive() {
        let delete = SystemPagesServerRequest.deleteBackup(id: "a1")
        #expect(delete.call.transport == .webSocket(type: "backup/delete"))
        #expect(delete.call.fields == ["backup_id": "a1"])
        #expect(delete.changesServer)
        #expect(delete.isDestructive)
        let restore = SystemPagesServerRequest.restoreBackup(BackupRestoreParameters(
            backupId: "a1",
            agentId: "backup.local",
            password: "key",
            restoreAddons: ["core_mosquitto"],
            restoreDatabase: true,
            restoreFolders: ["media"],
            restoreHomeAssistant: true
        ))
        #expect(restore.call.transport == .webSocket(type: "backup/restore"))
        #expect(restore.call.fields == [
            "backup_id": "a1",
            "agent_id": "backup.local",
            "password": "key",
            "restore_addons": ["core_mosquitto"],
            "restore_database": true,
            "restore_folders": ["media"],
            "restore_homeassistant": true,
        ])
        #expect(restore.isDestructive)
        #expect(BackupRestoreParameters(backupId: "a", agentId: "b").value == ["backup_id": "a", "agent_id": "b"])
    }

    @Test
    func savingTheSettingsSendsThemWhole() {
        var settings = BackupSettings(
            agentIds: ["backup.local"],
            includeAllAddons: true,
            includeDatabase: true,
            password: "key",
            retention: BackupRetention(copies: 3),
            recurrence: .daily
        )
        settings.setRecurrence(.customDays)
        settings.toggle(.sun)
        settings.toggle(.mon)
        settings.toggle(.mon)
        let request = SystemPagesServerRequest.updateBackupConfig(settings.update)
        #expect(request.call.transport == .webSocket(type: "backup/config/update"))
        #expect(request.changesServer)
        #expect(!request.isDestructive)
        #expect(request.call.fields == .object([
            "create_backup": .object([
                "agent_ids": ["backup.local"],
                "include_folders": [],
                "include_database": true,
                "include_addons": [],
                "include_all_addons": true,
                "password": "key",
            ]),
            "retention": .object(["copies": 3, "days": .null]),
            "schedule": .object([
                "recurrence": "custom_days",
                "time": .null,
                "days": ["mon", "tue", "wed", "thu", "fri", "sat"],
            ]),
        ]))
        #expect(BackupSettings.protection(of: "hassio.share", isProtected: false).value
            == ["agents": ["hassio.share": ["protected": false]]])
    }

    @Test
    func anAgentKeepsItsOwnNumberOfBackups() {
        let settings = BackupSettings(value: ["config": .object(["agents": .object([
            "backup.local": .object(["protected": true, "retention": .object(["copies": 5, "days": .null])]),
            "hassio.share": .object(["protected": true, "retention": .object(["copies": .null, "days": .null])]),
            "cloud.cloud": .object(["protected": true, "retention": .null]),
        ])])])
        #expect(settings.agentRetention == [
            "backup.local": BackupRetention(copies: 5),
            "hassio.share": BackupRetention(),
        ])
        #expect(BackupSettings.retention(of: "backup.local", BackupRetention(days: 7)).value == .object([
            "agents": .object(["backup.local": .object(["retention": .object(["copies": .null, "days": 7])])]),
        ]))
        #expect(BackupSettings.retention(of: "backup.local", nil).value == .object([
            "agents": .object(["backup.local": .object(["retention": .null])]),
        ]))
    }

    @Test
    func aNewKeyIsSentAlone() {
        #expect(BackupSettings.encryptionKey("new").value == ["create_backup": ["password": "new"]])
    }

    @Test
    func signingAPath() {
        let sign = SystemPagesServerRequest.signPath("/api/backup/download/a1?agent_id=backup.local", expires: nil)
        #expect(sign.call.transport == .webSocket(type: "auth/sign_path"))
        #expect(sign.call.fields == ["path": "/api/backup/download/a1?agent_id=backup.local"])
        #expect(SystemPagesServerRequest.signPath("/a", expires: 30).call.fields == ["path": "/a", "expires": 30])
    }
}
