import Foundation

/// A signal strength as the device statistics write it (`_computeRSSI`): a figure in dBm, or the
/// reason there is none.
public enum ZWaveJSSignalStrength: Equatable, Sendable {
    case dBm(Int)
    case error(ZWaveJSRSSIError)

    public init(rssi: Int) {
        self = ZWaveJSRSSIError(rawValue: rssi).map(Self.error) ?? .dBm(rssi)
    }
}
