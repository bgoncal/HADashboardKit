import Foundation

/// How full the server's disk is, from the Supervisor's `/host/info`: in gigabytes, as it counts
/// them.
public struct StorageInfo: Equatable, Sendable {
    public var used: Double
    public var free: Double
    public var total: Double
    /// How worn the drive is, in percent, when it says.
    public var lifetimeUsed: Double?

    public init(used: Double, free: Double, total: Double, lifetimeUsed: Double? = nil) {
        self.used = used
        self.free = free
        self.total = total
        self.lifetimeUsed = lifetimeUsed
    }

    /// The disk of a `/host/info` answer; `nil` without its size.
    public init?(value: HADashboardValue) {
        guard let total = value["disk_total"]?.doubleValue, total > 0 else {
            return nil
        }
        let free = value["disk_free"]?.doubleValue ?? 0
        self.init(
            used: value["disk_used"]?.doubleValue ?? total - free,
            free: free,
            total: total,
            lifetimeUsed: value["disk_life_time"]?.doubleValue
        )
    }

    /// The part of the disk that is used, from 0 to 1.
    public var fractionUsed: Double {
        min(max((total - free) / total, 0), 1)
    }
}
