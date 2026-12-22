import Foundation

/// The scanners, by their address, kept as the frontend's collection keeps them from the messages
/// of `bluetooth/subscribe_scanner_details`.
public struct BluetoothScanners: Equatable, Sendable {
    public private(set) var bySource: [String: BluetoothScannerDetails] = [:]

    public init() {}

    /// Takes a message in: `add` sets by address, `remove` drops.
    public mutating func apply(_ message: HADashboardValue) {
        for added in (message["add"]?.arrayValue ?? []).compactMap(BluetoothScannerDetails.init(value:)) {
            bySource[added.source] = added
        }
        for removed in message["remove"]?.arrayValue ?? [] {
            if let source = removed["source"]?.stringValue {
                bySource[source] = nil
            }
        }
    }

    public subscript(source: String) -> BluetoothScannerDetails? {
        bySource[source]
    }

    /// The scanners by name, for a list that is drawn the same way each time.
    public var sorted: [BluetoothScannerDetails] {
        bySource.values.sorted { ($0.name, $0.source) < ($1.name, $1.source) }
    }
}
