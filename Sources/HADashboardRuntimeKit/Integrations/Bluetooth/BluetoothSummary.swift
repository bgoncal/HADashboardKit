import Foundation

/// What the Bluetooth dashboard says at its top (`bluetooth-config-dashboard`): whether the
/// network is up, and how many connection slots are in use.
public struct BluetoothSummary: Equatable, Sendable {
    /// How the network is: `status_online`, `status_warning`, `status_offline`.
    public enum Status: String, CaseIterable, Sendable {
        case online
        case warning
        case offline
    }

    /// The enabled adapters; `nil` until the entries and the devices are read.
    public var adapterCount: Int?
    public var totalSlots: Int
    public var usedSlots: Int
    public var hasMismatch: Bool

    public init(adapterCount: Int?, allocations: [BluetoothAllocation], states: [BluetoothScannerState]) {
        self.adapterCount = adapterCount
        self.totalSlots = allocations.reduce(0) { $0 + $1.slots }
        self.usedSlots = allocations.reduce(0) { $0 + $1.used }
        self.hasMismatch = states.contains(where: \.isMismatch)
    }

    /// Offline without an adapter, a warning when a scanner is in another mode than asked, online
    /// otherwise (also while the adapters are not counted yet, as the frontend's is).
    public var status: Status {
        if adapterCount == 0 {
            return .offline
        }
        return hasMismatch ? .warning : .online
    }
}
