import Foundation

/// How busy the machine is at a moment (`SystemStatusStreamMessage` of
/// `hardware/subscribe_system_status`): the share of its processor in use, and of its memory.
public struct SystemStatus: Equatable, Sendable {
    public var cpuPercent: Double
    public var memoryUsedPercent: Double
    public var memoryUsedMB: Double
    public var memoryFreeMB: Double
    public var date: Date?

    public init(
        cpuPercent: Double,
        memoryUsedPercent: Double,
        memoryUsedMB: Double,
        memoryFreeMB: Double,
        date: Date? = nil
    ) {
        self.cpuPercent = cpuPercent
        self.memoryUsedPercent = memoryUsedPercent
        self.memoryUsedMB = memoryUsedMB
        self.memoryFreeMB = memoryFreeMB
        self.date = date
    }

    /// `nil` for a message without the processor's share.
    public init?(value: HADashboardValue) {
        guard let cpu = value["cpu_percent"]?.doubleValue else {
            return nil
        }
        self.init(
            cpuPercent: cpu,
            memoryUsedPercent: value["memory_used_percent"]?.doubleValue ?? 0,
            memoryUsedMB: value["memory_used_mb"]?.doubleValue ?? 0,
            memoryFreeMB: value["memory_free_mb"]?.doubleValue ?? 0,
            date: ServerDate.date(value["timestamp"])
        )
    }

    /// The memory in use, in GB, as the frontend writes it (`memory_used_mb / 1024`).
    public var memoryUsedGB: Double {
        memoryUsedMB / 1024
    }

    /// All of the memory, in GB (`(memory_used_mb + memory_free_mb) / 1024`).
    public var memoryTotalGB: Double {
        (memoryUsedMB + memoryFreeMB) / 1024
    }
}
