import Foundation

/// A scanner's connection slots (`BluetoothAllocationsData`).
public struct BluetoothAllocation: Equatable, Sendable {
    public var source: String
    public var slots: Int
    public var free: Int
    /// The addresses of the devices that hold a slot.
    public var allocated: [String]

    /// The slots in use.
    public var used: Int {
        slots - free
    }

    public init?(value: HADashboardValue) {
        guard let source = value["source"]?.stringValue else {
            return nil
        }
        self.source = source
        self.slots = value["slots"]?.intValue ?? 0
        self.free = value["free"]?.intValue ?? 0
        self.allocated = value["allocated"]?.arrayValue?.compactMap(\.stringValue) ?? []
    }

    /// The allocations of a message of `bluetooth/subscribe_connection_allocations`.
    public static func list(from message: HADashboardValue) -> [BluetoothAllocation] {
        (message.arrayValue ?? []).compactMap(BluetoothAllocation.init(value:))
    }
}
