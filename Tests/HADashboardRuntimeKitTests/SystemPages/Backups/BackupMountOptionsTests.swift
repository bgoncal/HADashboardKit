import HADashboardRuntimeKit
import Testing

/// The storages the Supervisor's own backups can go to, of a `GET /mounts` answer.
struct BackupMountOptionsTests {
    private func value(default name: HADashboardValue) -> HADashboardValue {
        .object([
            "default_backup_mount": name,
            "mounts": [
                ["name": "zeta", "usage": "backup", "type": "cifs", "state": "active"],
                ["name": "films", "usage": "media", "type": "nfs", "state": "active"],
                ["name": "Beta", "usage": "backup", "type": "nfs", "state": "active"],
                ["name": "alpha", "usage": "backup", "type": "disk", "state": "active"],
                ["name": "odd", "usage": "backup", "type": "floppy", "state": "active"],
            ],
        ])
    }

    @Test
    func theStorageInUseComesFirst() {
        let options = BackupMountOptions(value: value(default: "zeta"))
        #expect(options.defaultMount == "zeta")
        #expect(options.mounts.map(\.name) == ["zeta", "alpha", "Beta"])
        #expect(!options.offersDataDiskFirst)
    }

    @Test(arguments: [HADashboardValue.null, "", "/backup"])
    func theDataDiskIsNoMount(_ name: HADashboardValue) {
        let options = BackupMountOptions(value: value(default: name))
        #expect(options.defaultMount == nil)
        #expect(options.mounts.map(\.name) == ["alpha", "Beta", "zeta"])
        #expect(options.offersDataDiskFirst)
    }
}
