import Foundation

/// The mode a scanner scans in and the one it was asked for (`BluetoothScannerState`).
public struct BluetoothScannerState: Equatable, Sendable {
    public var source: String
    public var adapter: String
    /// `nil` while the scanner is not scanning.
    public var currentMode: BluetoothScannerMode?
    public var requestedMode: BluetoothScannerMode?

    public init?(value: HADashboardValue) {
        guard let source = value["source"]?.stringValue else {
            return nil
        }
        self.source = source
        self.adapter = value["adapter"]?.stringValue ?? ""
        self.currentMode = BluetoothScannerMode(name: value["current_mode"]?.stringValue)
        self.requestedMode = BluetoothScannerMode(name: value["requested_mode"]?.stringValue)
    }

    /// `isScannerStateMismatch`: the scanner was asked for a mode and scans in another.
    public var isMismatch: Bool {
        requestedMode != .auto && currentMode != requestedMode
    }
}
