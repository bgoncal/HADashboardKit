import Foundation

/// A row of the connection monitor: a device that holds a connection slot of a scanner
/// (`BluetoothConnectionData`).
public struct BluetoothConnectionRow: Equatable, Identifiable, Sendable {
    public var address: String
    /// The scanner's address.
    public var source: String

    public var id: String { "\(source)|\(address)" }

    public init(address: String, source: String) {
        self.address = address
        self.source = source
    }

    /// The rows of the allocations kept so far, by scanner: one per address that holds a slot.
    public static func rows(from allocations: [String: BluetoothAllocation]) -> [BluetoothConnectionRow] {
        allocations.values.sorted { $0.source < $1.source }.flatMap { allocation in
            allocation.allocated.map { BluetoothConnectionRow(address: $0, source: allocation.source) }
        }
    }
}
