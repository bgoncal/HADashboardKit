import Foundation

/// What kind of scanner one is (`HaScannerType`).
public enum BluetoothScannerType: String, CaseIterable, Sendable {
    case usb
    case uart
    case remote
    /// A kind the server does not tell, or one this version does not know.
    case unknown

    public init(name: String?) {
        self = name.flatMap(Self.init(rawValue:)) ?? .unknown
    }
}
