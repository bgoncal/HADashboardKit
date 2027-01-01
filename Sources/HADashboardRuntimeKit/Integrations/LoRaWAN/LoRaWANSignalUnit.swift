import Foundation

/// The units a reception's figures are written in.
public enum LoRaWANSignalUnit: String, CaseIterable, Sendable {
    /// The RSSI's.
    case decibelMilliwatts = "dBm"
    /// The SNR's and the downlink margin's.
    case decibels = "dB"

    /// A figure with its unit, or a dash for one the gateway did not send.
    public func text(_ value: Double?) -> String {
        guard let value else {
            return "—"
        }
        let number = value.rounded() == value && abs(value) < 1e9 ? String(Int(value)) : String(value)
        return "\(number) \(rawValue)"
    }
}
