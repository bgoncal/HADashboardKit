import Foundation

/// A scanner: an adapter of the server or a proxy (`BluetoothScannerDetails`).
public struct BluetoothScannerDetails: Equatable, Sendable {
    /// The scanner's address, which advertisements and allocations name it by.
    public var source: String
    public var connectable: Bool
    public var name: String
    public var adapter: String
    public var type: BluetoothScannerType

    public init?(value: HADashboardValue) {
        guard let source = value["source"]?.stringValue else {
            return nil
        }
        self.source = source
        self.connectable = value["connectable"]?.boolValue ?? false
        self.name = value["name"]?.stringValue ?? ""
        self.adapter = value["adapter"]?.stringValue ?? ""
        self.type = BluetoothScannerType(name: value["scanner_type"]?.stringValue)
    }
}
