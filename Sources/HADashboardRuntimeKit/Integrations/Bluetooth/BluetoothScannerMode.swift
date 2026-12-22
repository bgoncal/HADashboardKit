import Foundation

/// The mode a scanner scans in, or was asked to (`BluetoothScannerMode`,
/// `BluetoothScannerRequestedMode`). The server says `null` for a scanner that is not scanning.
public enum BluetoothScannerMode: String, CaseIterable, Sendable {
    case active
    case passive
    /// Only asked for: the scanner picks.
    case auto
    /// A mode this version does not know.
    case unknown

    /// The mode the server names; `nil` when it names none.
    public init?(name: String?) {
        guard let name else {
            return nil
        }
        self = Self(rawValue: name) ?? .unknown
    }
}
