import Foundation
@testable import HADashboardRuntimeKit
import Testing

/// Setting up the automatic backups, against `dialog-backup-onboarding.ts` and `data/backup.ts`.
@Suite
struct BackupSetupTests {
    @Test
    func aKeyIsSevenGroupsOfFour() {
        let key = BackupEncryptionKey.generate()
        let groups = key.split(separator: "-")
        #expect(groups.count == 7)
        #expect(groups.allSatisfy { $0.count == 4 })
        #expect(key.allSatisfy { $0 == "-" || BackupEncryptionKey.characters.contains($0) })
        #expect(BackupEncryptionKey.generate() != key)
    }

    @Test
    func steps() {
        #expect(BackupSetupStep.steps(skipsWelcome: false, hasKey: false)
            == [.welcome, .key, .setup, .schedule, .data, .locations])
        #expect(BackupSetupStep.steps(skipsWelcome: true, hasKey: false)
            == [.key, .setup, .schedule, .data, .locations])
        #expect(BackupSetupStep.steps(skipsWelcome: false, hasKey: true)
            == [.setup, .schedule, .data, .locations])
        #expect(BackupSetupStep.allCases.filter(\.savesOnNext) == [.schedule, .data, .locations])
    }

    @Test
    func recommendedSettings() {
        #expect(BackupSettings.recommendedAgentIds(hasSupervisor: false, isSignedInToCloud: false)
            == ["backup.local"])
        #expect(BackupSettings.recommendedAgentIds(hasSupervisor: true, isSignedInToCloud: true)
            == ["hassio.local", "cloud.cloud"])
        let settings = BackupSettings.recommended(agentIds: ["backup.local"], password: "key")
        #expect(settings.setupUpdate(isDone: false, hasSupervisor: false).value == .object([
            "create_backup": .object([
                "agent_ids": ["backup.local"],
                "include_database": true,
                "password": "key",
            ]),
            "retention": .object(["copies": 3, "days": .null]),
            "schedule": .object(["recurrence": "daily", "time": .null, "days": []]),
            "automatic_backups_configured": false,
        ]))
    }

    @Test
    func onlyASupervisorHasFoldersAndApps() {
        let settings = BackupSettings.recommended(agentIds: ["hassio.local"], password: nil)
        let update = settings.setupUpdate(isDone: true, hasSupervisor: true).value
        #expect(update["automatic_backups_configured"] == true)
        #expect(update["create_backup"] == .object([
            "agent_ids": ["hassio.local"],
            "include_folders": [],
            "include_database": true,
            "include_addons": [],
            "include_all_addons": true,
            "password": .null,
        ]))
    }

    @Test
    func emergencyKit() {
        var kit = BackupEmergencyKit(
            key: "ABCD-1234",
            locationName: "Lake house",
            serverURL: "http://ha.example",
            date: "December 24, 2026 at 12:00",
            numericDate: "12/24/2026, 12:00"
        )
        #expect(kit.text(BackupEmergencyKitWords()) == """
        Home Assistant Backup Emergency Kit

        This emergency kit contains your backup encryption key. \
        You need this key to be able to restore your Home Assistant backups.

        Date: December 24, 2026 at 12:00

        Instance:
        Lake house

        URL:
        http://ha.example

        Encryption key:
        ABCD-1234

        For more information, visit https://www.home-assistant.io/more-info/backup-emergency-kit
        """)
        #expect(kit.fileName == "home_assistant_backup_emergency_kit_12-24-2026_12-00.txt")
        kit.isOldKey = true
        #expect(kit.fileName == "home_assistant_backup_emergency_kit_old_12-24-2026_12-00.txt")
    }

    @Test
    func uploading() {
        let file = URL(fileURLWithPath: "/tmp/My backup.TAR")
        #expect(BackupUpload.isSupported(file))
        #expect(!BackupUpload.isSupported(URL(fileURLWithPath: "/tmp/My backup.zip")))
        let request = SystemPagesServerRequest.uploadBackup(BackupUpload(file: file, agentIds: ["backup.local", "a.b+c"]))
        #expect(request.call.transport
            == .rest(method: .post, path: "/api/backup/upload?agent_id=backup.local&agent_id=a.b%2Bc"))
        #expect(request.call.key == "POST /api/backup/upload")
        #expect(request.call.upload
            == SystemPagesFileUpload(file: file, fileName: "My backup.TAR", contentType: "application/x-tar"))
        #expect(request.changesServer)
        #expect(!request.isDestructive)
        #expect(SystemPagesServerRequest.backupInfo.call.upload == nil)
    }

    @Test
    func supervisorUpdateSettings() {
        let value: HADashboardValue = [
            "add_on_backup_before_update": true,
            "add_on_backup_retain_copies": 2,
            "core_backup_before_update": false,
        ]
        let settings = SupervisorUpdateSettings(value: value)
        #expect(settings == SupervisorUpdateSettings(backsUpApps: true, appBackupCopies: 2, backsUpCore: false))
        #expect(SupervisorUpdateSettings(value: [:]) == SupervisorUpdateSettings())
        #expect(SystemPagesServerRequest.setSupervisorUpdateConfig(settings).call
            == .write("hassio/update/config/update", value))
    }

    @Test
    func defaultBackupLocation() {
        let own = SystemPagesServerRequest.setDefaultBackupMount(name: nil).call
        #expect(own.key == "supervisor/api POST /mounts/options")
        #expect(own.changesServer)
        #expect(own.fields == .object([
            "endpoint": "/mounts/options",
            "method": "post",
            "timeout": .null,
            "data": .object(["default_backup_mount": .null]),
        ]))
        #expect(SystemPagesServerRequest.setDefaultBackupMount(name: "nas").call.fields["data"]
            == ["default_backup_mount": "nas"])
    }
}
