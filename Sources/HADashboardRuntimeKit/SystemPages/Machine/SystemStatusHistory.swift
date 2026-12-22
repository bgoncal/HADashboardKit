import Foundation

/// The machine's last readings, oldest first, as the hardware page charts them: the frontend
/// keeps the last sixty (`DATASAMPLES`), one every five seconds.
public struct SystemStatusHistory: Equatable, Sendable {
    public static let capacity = 60

    public private(set) var samples: [SystemStatus] = []

    public init() {}

    /// The newest reading, which the page writes out.
    public var latest: SystemStatus? {
        samples.last
    }

    /// Adds a reading, dropping the oldest beyond the capacity.
    public mutating func append(_ status: SystemStatus) {
        samples.append(status)
        if samples.count > Self.capacity {
            samples.removeFirst(samples.count - Self.capacity)
        }
    }
}
