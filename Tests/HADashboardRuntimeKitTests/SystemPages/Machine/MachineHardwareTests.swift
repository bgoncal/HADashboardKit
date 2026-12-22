import Foundation
import HADashboardRuntimeKit
import Testing

/// The hardware pages' requests and readings, against `ha-config-hardware-overview.ts`,
/// `data/hardware.ts` and `data/hassio/host.ts`.
@Suite
struct MachineHardwareTests {
    @Test
    func requests() {
        #expect(SystemPagesServerRequest.hardwareInfo.call == .read("hardware/info"))
        let system = SystemPagesServerRequest.operatingSystemInfo.call
        #expect(system.fields == ["endpoint": "/os/info", "method": "get"])
        #expect(system.key == "supervisor/api GET /os/info")
        #expect(!system.changesServer)
        let devices = SystemPagesServerRequest.supervisorHardware.call
        #expect(devices.fields == ["endpoint": "/hardware/info", "method": "get"])
        #expect(!devices.changesServer)
        #expect(SystemPagesSubscription.systemStatus.call == .read("hardware/subscribe_system_status"))
    }

    @Test
    func readsAReading() throws {
        let status = try #require(SystemStatus(value: [
            "cpu_percent": 12.5,
            "memory_used_percent": 41.2,
            "memory_used_mb": 3072,
            "memory_free_mb": 5120,
            "timestamp": "2026-06-01T10:00:05.123456+00:00",
        ]))
        #expect(status.cpuPercent == 12.5)
        #expect(status.memoryUsedPercent == 41.2)
        #expect(status.memoryUsedGB == 3)
        #expect(status.memoryTotalGB == 8)
        #expect(status.date != nil)
        #expect(SystemStatus(value: ["memory_used_mb": 1]) == nil)
    }

    @Test
    func keepsTheLastSixtyReadings() {
        var history = SystemStatusHistory()
        #expect(history.latest == nil)
        for index in 0 ..< 75 {
            history.append(SystemStatus(
                cpuPercent: Double(index),
                memoryUsedPercent: 0,
                memoryUsedMB: 0,
                memoryFreeMB: 0
            ))
        }
        #expect(history.samples.count == SystemStatusHistory.capacity)
        #expect(history.samples.first?.cpuPercent == 15)
        #expect(history.latest?.cpuPercent == 74)
    }

    @Test
    func addresses() {
        #expect(SystemPagesRoute(address: "/config/hardware") == .hardware)
        #expect(SystemPagesRoute(address: "/config/hardware/overview") == .hardware)
        #expect(SystemPagesRoute(address: "/config/hardware/all") == .hardwareAll)
        #expect(SystemPagesRoute.hardware.address == "/config/hardware/overview")
        #expect(SystemPagesRoute.hardwareAll.address == "/config/hardware/all")
        // `beforeRender`: without a Supervisor the list of all hardware is the overview.
        #expect(SystemPagesRoute.hardwareAll.resolved(hasSupervisor: false) == .hardware)
        #expect(SystemPagesRoute.hardwareAll.resolved(hasSupervisor: true) == .hardwareAll)
        #expect(SystemPagesRoute.hardware.resolved(hasSupervisor: false) == .hardware)
        #expect(SystemPagesRoute.storage.resolved(hasSupervisor: false) == .storage)
    }
}

/// The storage's additions, against `data/supervisor/mounts.ts`, `data/hassio/host.ts` and
/// `dialog-move-datadisk.ts`.
@Suite
struct MachineStorageTests {
    @Test
    func vocabularies() {
        #expect(SupervisorMountType.allCases.map(\.rawValue) == ["bind", "cifs", "disk", "nfs", "unknown"])
        #expect(SupervisorMountUsage.allCases.map(\.rawValue) == ["backup", "media", "share", "unknown"])
        #expect(SupervisorMountState.allCases.map(\.rawValue) == [
            "active", "activating", "deactivating", "failed", "inactive", "maintenance", "reloading", "unknown",
        ])
    }

    @Test
    func requests() {
        let mounts = SystemPagesServerRequest.supervisorMounts.call
        #expect(mounts.fields == .object(["endpoint": "/mounts", "method": "get", "timeout": .null]))
        #expect(!mounts.changesServer)
        let reload = SystemPagesServerRequest.reloadMount(name: "films").call
        #expect(reload.fields == .object(["endpoint": "/mounts/films/reload", "method": "post", "timeout": .null]))
        #expect(reload.changesServer)
        #expect(!reload.isDestructive)
        let disks = SystemPagesServerRequest.dataDisks.call
        #expect(disks.fields == .object(["endpoint": "/os/datadisk/list", "method": "get", "timeout": .null]))
        let move = SystemPagesServerRequest.moveDataDisk(device: "Samsung-T7").call
        #expect(move.fields == .object([
            "endpoint": "/os/datadisk/move",
            "method": "post",
            "timeout": .null,
            "data": ["device": "Samsung-T7"],
        ]))
        #expect(move.changesServer)
        #expect(move.isDestructive)
        #expect(move.key == "supervisor/api POST /os/datadisk/move")
        #expect(SystemPagesRoute(address: "/config/storage") == .storage)
    }

    @Test
    func mounts() {
        let mounts = SupervisorMount.list(value: [
            "mounts": [
                [
                    "name": "nas", "usage": "backup", "type": "cifs", "state": "active", "server": "192.0.2.20",
                    "share": "b",
                ],
                [
                    "name": "films", "usage": "media", "type": "nfs", "read_only": true, "state": "failed",
                    "server": "nas.example.com", "port": 2049, "path": "/volume1/films",
                ],
                ["name": "archive", "usage": "share", "type": "disk", "uuid": "0d4b", "filesystem": "ext4"],
                ["name": "new", "type": "tape", "state": "spinning"],
                ["type": "nfs"],
            ],
        ])
        #expect(mounts.map(\.name) == ["nas", "films", "archive", "new"])
        #expect(mounts[0].summary == "192.0.2.20:b")
        #expect(mounts[1].summary == "nas.example.com:2049/volume1/films")
        #expect(mounts[1].state == .failed)
        #expect(mounts[1].isReadOnly)
        #expect(mounts[2].summary == "ext4 • 0d4b")
        #expect(mounts[2].state == nil)
        #expect(mounts[3].type == .unknown)
        #expect(mounts[3].state == .unknown)
        #expect(mounts[3].usage == nil)
    }

    @Test
    func dataDisks() {
        let disks = DataDisk.list(value: [
            "devices": ["/dev/sda"],
            "disks": [["name": "T7", "vendor": "Samsung", "model": "PSSD", "serial": "S6", "size": 1000, "id": "t7"]],
        ])
        #expect(disks == [DataDisk(id: "t7", name: "T7", vendor: "Samsung", model: "PSSD", serial: "S6", size: 1000)])
        #expect(DataDisk.list(value: ["devices": [], "disks": [["id": "t7"]]]).isEmpty)
        // 31.4 GB at 30 MB/s is 17.4 minutes, a 45 s startup four times over is 3: rounded up to 30.
        #expect(DataDisk.moveMinutes(diskUsedGB: 31.4, startupSeconds: 45) == 30)
        #expect(DataDisk.moveMinutes(diskUsedGB: 9, startupSeconds: nil) == 10)
    }
}
