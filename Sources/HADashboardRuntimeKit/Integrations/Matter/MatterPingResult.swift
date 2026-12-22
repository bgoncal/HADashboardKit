import Foundation

/// How a ping of a Matter device went, address by address (`MatterPingResult`).
public struct MatterPingResult: Equatable, Sendable {
    /// An address and whether it answered.
    public struct Entry: Equatable, Identifiable, Sendable {
        public var address: String
        public var isReachable: Bool

        public var id: String {
            address
        }

        public init(address: String, isReachable: Bool) {
            self.address = address
            self.isReachable = isReachable
        }
    }

    /// Sorted by address, to be listed the same way each time.
    public var entries: [Entry]

    public init(entries: [Entry]) {
        self.entries = entries
    }

    public init(value: HADashboardValue) {
        self.init(entries: (value.objectValue ?? [:]).map { address, answered in
            Entry(address: address, isReachable: answered.boolValue ?? false)
        }.sorted { $0.address < $1.address })
    }
}
