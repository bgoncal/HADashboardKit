import Foundation

/// What a running app uses (`HassioStats`), of which its page shows the two percentages.
public struct AppStats: Equatable, Sendable {
    public var cpuPercent: Double
    public var memoryPercent: Double
    public var memoryUsage: Double
    public var memoryLimit: Double

    public init(cpuPercent: Double = 0, memoryPercent: Double = 0, memoryUsage: Double = 0, memoryLimit: Double = 0) {
        self.cpuPercent = cpuPercent
        self.memoryPercent = memoryPercent
        self.memoryUsage = memoryUsage
        self.memoryLimit = memoryLimit
    }

    public init(value: HADashboardValue) {
        self.init(
            cpuPercent: value["cpu_percent"]?.doubleValue ?? 0,
            memoryPercent: value["memory_percent"]?.doubleValue ?? 0,
            memoryUsage: value["memory_usage"]?.doubleValue ?? 0,
            memoryLimit: value["memory_limit"]?.doubleValue ?? 0
        )
    }
}
