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
    }
}
